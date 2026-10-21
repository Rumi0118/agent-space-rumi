#requires -Version 5.1
# Upstream baseline behavior (v2.21.0): published / changed paths / baseline are judged against the upstream commit,
# never against a lagging or dirty working repo. Uses only temp git repos and a local bare upstream.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host "FAIL: upstream-baseline.ps1 missing"; exit 1 }
. $helper
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('ub-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
function G([string]$repo, [string[]]$a) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $repo -c user.name=t -c user.email=t@t -c core.autocrlf=false -c init.defaultBranch=master @a 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Runner([string]$repo) { return { param($a) G $repo $a }.GetNewClosure() }
function Put([string]$repo, [string]$rel, [string]$t) { [IO.File]::WriteAllText((Join-Path $repo $rel), $t, $utf8) }
function Sha([string]$repo, [string]$rev) { return (G $repo @('rev-parse', $rev)).Out.Trim() }

$up = Join-Path $tmp 'upstream.git'
$w = Join-Path $tmp 'work'
New-Item -ItemType Directory -Force -Path $up, $w | Out-Null
[void](G $up @('init', '-q', '--bare'))
[void](G $w @('init', '-q'))
[void](G $w @('remote', 'add', 'origin', $up))
Put $w 'a.txt' 'one'
[void](G $w @('add', '-A')); [void](G $w @('commit', '-q', '-m', 'c1'))
$c1 = Sha $w 'HEAD'
Put $w 'b.txt' 'two'
[void](G $w @('add', '-A')); [void](G $w @('commit', '-q', '-m', 'c2 adds b'))
$c2 = Sha $w 'HEAD'
[void](G $w @('push', '-q', 'origin', 'master'))
# the working repo now lags upstream and is dirty
[void](G $w @('reset', '-q', '--hard', $c1))
Put $w 'a.txt' 'edited by someone else, not committed'
Put $w 'untracked.txt' 'x'
# a commit the working repo knows but upstream does not
[void](G $w @('checkout', '-q', '-b', 'side'))
Put $w 'c.txt' 'three'
[void](G $w @('add', 'c.txt')); [void](G $w @('commit', '-q', '-m', 'c3 unpushed'))
$c3 = Sha $w 'HEAD'
[void](G $w @('checkout', '-q', 'master'))
$run = Runner $w
$fake = 'a' * 40

# 1. published: a commit that is on upstream but newer than the lagging repo's HEAD is reported published
$r = Test-CommitPublished -RunGit $run -Remote origin -Branch master -Commit $c2
if (-not $r.Ok) { $fail += "published: c2 is on upstream but reported not ok: $($r.Message)" }
if ($r.Ok -and $r.Message -notmatch 'lags upstream') { $fail += "published: lag is not noted: $($r.Message)" }

# 2. default target: the repo's own HEAD (c1) is on upstream -> ok, lag noted, no failure
$r = Test-CommitPublished -RunGit $run -Remote origin -Branch master
if (-not $r.Ok -or -not $r.Lag) { $fail += "default HEAD: expected Ok and Lag: $($r.Message)" }

# 3. known to the repo, absent from upstream -> NOT PUSHED TO UPSTREAM (and only that marker)
$r = Test-CommitPublished -RunGit $run -Remote origin -Branch master -Commit $c3
if ($r.Ok -or $r.Message -notmatch 'NOT PUSHED TO UPSTREAM' -or $r.Message -match 'MAIN TREE LAGS') { $fail += "unpushed: wrong result: $($r.Message)" }

# 4. unknown to a lagging repo -> MAIN TREE LAGS UPSTREAM (and only that marker)
$r = Test-CommitPublished -RunGit $run -Remote origin -Branch master -Commit $fake
if ($r.Ok -or $r.Message -notmatch 'MAIN TREE LAGS UPSTREAM' -or $r.Message -match 'NOT PUSHED') { $fail += "lagging-unknown: wrong result: $($r.Message)" }

# 5. upstream unreachable -> fail closed
$bad = Join-Path $tmp 'badwork'
New-Item -ItemType Directory -Force -Path $bad | Out-Null
[void](G $bad @('init', '-q'))
[void](G $bad @('remote', 'add', 'origin', (Join-Path $tmp 'does-not-exist.git')))
Put $bad 'f.txt' 'x'
[void](G $bad @('add', '-A')); [void](G $bad @('commit', '-q', '-m', 'x'))
$threw = $false
try { [void](Test-CommitPublished -RunGit (Runner $bad) -Remote origin -Branch master) } catch { $threw = ($_.Exception.Message -match 'unverifiable') }
if (-not $threw) { $fail += 'unreachable upstream did not fail closed' }

# 6. diff-paths / rev-parse / log default to the upstream tip, not the lagging repo's HEAD or working files
$d = Invoke-UpstreamDiffPaths -RunGit $run -Remote origin -Branch master -BaseRef $c1 -PathList @('.')
if ($d -notmatch 'b\.txt') { $fail += "diff-paths: upstream change b.txt missing: [$d]" }
if ($d -match 'a\.txt|untracked') { $fail += "diff-paths: working-tree files leaked: [$d]" }
$rp = Invoke-UpstreamRevParse -RunGit $run -Remote origin -Branch master
if ($rp -ne $c2) { $fail += "rev-parse: expected upstream tip $c2, got $rp" }
$lg = Invoke-UpstreamLog -RunGit $run -Remote origin -Branch master -Count 5
if ($lg -notmatch 'c2 adds b') { $fail += "log: upstream commit missing: [$lg]" }
# an explicit -Ref wins and needs no fetch
$rp = Invoke-UpstreamRevParse -RunGit $run -Remote origin -Branch master -Ref $c1
if ($rp -ne $c1) { $fail += "rev-parse -Ref: expected $c1, got $rp" }
$threw = $false
try { [void](Invoke-UpstreamRevParse -RunGit $run -Remote origin -Branch master -Ref '--evil') } catch { $threw = $true }
if (-not $threw) { $fail += 'rev-parse accepted an option-like -Ref' }

# 7. fetch-upstream-ref: dry run changes nothing; the real run adds only the private ref
$loc = Join-Path $tmp 'local'
New-Item -ItemType Directory -Force -Path $loc | Out-Null
[void](G $loc @('init', '-q'))
[void](G $loc @('remote', 'add', 'origin', $up))
Put $loc 'a.txt' 'local'
[void](G $loc @('add', '-A')); [void](G $loc @('commit', '-q', '-m', 'l1'))
$headBefore = Sha $loc 'HEAD'
$refsBefore = (G $loc @('for-each-ref', '--format=%(refname)')).Out
$dry = Invoke-FetchUpstreamRef -Repo $loc -Remote origin -Branch master -DryRun
if ($dry -notmatch 'DRY RUN' -or $dry -notmatch 'refs/sgb/upstream/origin/master') { $fail += "dry run text: $dry" }
if ((G $loc @('for-each-ref', '--format=%(refname)')).Out -ne $refsBefore) { $fail += 'dry run changed refs' }
$ok = Invoke-FetchUpstreamRef -Repo $loc -Remote origin -Branch master -Commit $c2
if ($ok -notmatch [regex]::Escape($c2)) { $fail += "fetch-upstream-ref result lacks upstream sha: $ok" }
if ((Sha $loc 'refs/sgb/upstream/origin/master') -ne $c2) { $fail += 'private ref does not point at the upstream tip' }
if ((Sha $loc 'HEAD') -ne $headBefore) { $fail += 'fetch-upstream-ref moved HEAD' }
if ((Get-Content -LiteralPath (Join-Path $loc 'a.txt') -Raw) -ne 'local') { $fail += 'fetch-upstream-ref touched working files' }
$extra = ((G $loc @('for-each-ref', '--format=%(refname)')).Out -split "`n") | Where-Object { $_ -and $refsBefore -notmatch [regex]::Escape($_) }
if (@($extra | Where-Object { $_ -notlike 'refs/sgb/upstream/*' }).Count) { $fail += "fetch-upstream-ref created refs outside the private namespace: $($extra -join ',')" }
$threw = $false
try { [void](Invoke-FetchUpstreamRef -Repo $loc -Remote origin -Branch master -Commit $c3) } catch { $threw = ($_.Exception.Message -match 'NOT PUSHED TO UPSTREAM') }
if (-not $threw) { $fail += 'fetch-upstream-ref -Commit with a commit absent from upstream did not fail with NOT PUSHED TO UPSTREAM' }

# 7b. a dirty local clone (uncommitted edit + untracked file) is byte-for-byte unchanged by fetch-upstream-ref
$dirty = Join-Path $tmp 'dirtyclone'
New-Item -ItemType Directory -Force -Path $dirty | Out-Null
[void](G $dirty @('init', '-q'))
[void](G $dirty @('remote', 'add', 'origin', $up))
Put $dirty 'a.txt' 'committed'
[void](G $dirty @('add', '-A')); [void](G $dirty @('commit', '-q', '-m', 'd1'))
Put $dirty 'a.txt' 'edited, not committed'
Put $dirty 'untracked.txt' 'untracked content'
function Snap([string]$repo) {
    $h = @{}
    foreach ($f in @('a.txt', 'untracked.txt')) { $h[$f] = (Get-FileHash -LiteralPath (Join-Path $repo $f) -Algorithm SHA256).Hash }
    $h['HEAD'] = Sha $repo 'HEAD'
    $h['branches'] = (G $repo @('for-each-ref', '--format=%(refname) %(objectname)', 'refs/heads')).Out
    $h['index'] = (G $repo @('ls-files', '-s')).Out
    $h['status'] = (G $repo @('status', '--porcelain')).Out
    return $h
}
$before = Snap $dirty
[void](Invoke-FetchUpstreamRef -Repo $dirty -Remote origin -Branch master -Commit $c2)
$after = Snap $dirty
foreach ($k in $before.Keys) { if ($before[$k] -ne $after[$k]) { $fail += "dirty clone: '$k' changed by fetch-upstream-ref" } }
if ((Sha $dirty 'refs/sgb/upstream/origin/master') -ne $c2) { $fail += 'dirty clone: private ref does not point at the upstream commit' }

# 8. publish hint names the sha and the follow-up actions
$hint = (Get-PublishedHint -Sha $c2 -Branch master) -join "`n"
foreach ($n in @($c2, 'fetch-upstream-ref', 'verify-published', 'read -Ref')) { if ($hint -notlike "*$n*") { $fail += "publish hint lacks '$n'" } }

Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
if ($fail.Count) { Write-Host ('FAIL: ' + ($fail -join '; ')); exit 1 }
Write-Host 'PASS'
exit 0
