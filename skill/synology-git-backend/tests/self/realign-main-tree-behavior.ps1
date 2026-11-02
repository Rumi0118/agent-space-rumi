#requires -Version 5.1
# realign-main-tree proof (v2.27.0): every path touched by each <tip>..HEAD commit must have the same blob at the tip.
# Uses only temp git repos and a local bare upstream. ASCII only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host "FAIL: upstream-baseline.ps1 missing"; exit 1 }
. $helper
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('rm-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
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
function Sha([string]$repo, [string]$rev) { return (G $repo $rev.Split(' ')).Out.Trim() }
function Commit([string]$repo, [string]$msg) { [void](G $repo @('add', '-A')); [void](G $repo @('commit', '-q', '-m', $msg)); return (G $repo @('rev-parse', 'HEAD')).Out.Trim() }

# Case A: ahead 3 / behind 4. Local commits were rewritten upstream: same final content, different shas.
$a = Join-Path $tmp 'a'; New-Item -ItemType Directory -Force -Path $a | Out-Null
[void](G $a @('init', '-q'))
Put $a 'base.txt' 'base'; $base = Commit $a 'base'
# local side: 3 commits
Put $a 'x.txt' 'x1'; [void](Commit $a 'l1')
Put $a 'y.txt' 'y1'; [void](Commit $a 'l2')
Put $a 'x.txt' 'x1'; Put $a 'z.txt' 'z1'; [void](Commit $a 'l3 adds z')
$localHead = Sha $a 'rev-parse HEAD'
# upstream side: 4 commits from base carrying the same final x/y/z plus more
[void](G $a @('checkout', '-q', '-b', 'up', $base))
Put $a 'x.txt' 'x1'; Put $a 'y.txt' 'y1'; [void](Commit $a 'u1')
Put $a 'z.txt' 'z1'; [void](Commit $a 'u2')
Put $a 'w.txt' 'w1'; [void](Commit $a 'u3')
Put $a 'w.txt' 'w2'; $tipA = Commit $a 'u4'
[void](G $a @('checkout', '-q', 'master'))
$r = Test-CommitsSupersededByUpstream -RunGit (Runner $a) -Head $localHead -Tip $tipA
if (-not $r.Ok) { $fail += "A: rewritten commits should be proven superseded: $($r.Diffs | ForEach-Object { $_.Path })" }
if ($r.CommitCount -ne 3) { $fail += "A: expected 3 commits examined, got $($r.CommitCount)" }

# Case B: a local commit carries content the tip lacks (changed blob, missing file, deleted file)
$b = Join-Path $tmp 'b'; New-Item -ItemType Directory -Force -Path $b | Out-Null
[void](G $b @('init', '-q'))
Put $b 'f.txt' 'one'; Put $b 'gone.txt' 'keep'; $bb = Commit $b 'base'
Put $b 'f.txt' 'LOCAL ONLY'; Put $b 'new.txt' 'n'; [void](G $b @('rm', '-q', 'gone.txt')); $bad = Commit $b 'local-only'
$bHead = Sha $b 'rev-parse HEAD'
[void](G $b @('checkout', '-q', '-b', 'up', $bb))
Put $b 'f.txt' 'upstream version'; $tipB = Commit $b 'u'
[void](G $b @('checkout', '-q', 'master'))
$headBefore = Sha $b 'rev-parse HEAD'
$r = Test-CommitsSupersededByUpstream -RunGit (Runner $b) -Head $bHead -Tip $tipB
if ($r.Ok) { $fail += "B: unsuperseded commit must not be Ok" }
$paths = @($r.Diffs | ForEach-Object { $_.Path })
foreach ($p in 'f.txt', 'new.txt', 'gone.txt') { if ($paths -notcontains $p) { $fail += "B: path $p not listed" } }
foreach ($d in @($r.Diffs)) { if ($d.Commit -ne $bad) { $fail += "B: diff names the wrong commit $($d.Commit)" }; if (-not $d.Kind) { $fail += "B: diff of $($d.Path) has no kind" } }
if ((Sha $b 'rev-parse HEAD') -ne $headBefore) { $fail += "B: HEAD moved" }

# Case C: HEAD is an ancestor of the tip (no local-only commits) -> Ok with 0 commits
$r = Test-CommitsSupersededByUpstream -RunGit (Runner $b) -Head $bb -Tip $tipB
if (-not $r.Ok -or $r.CommitCount -ne 0) { $fail += "C: nothing ahead should be Ok with 0 commits" }

Remove-Item -Recurse -Force -LiteralPath $tmp -ErrorAction SilentlyContinue
if ($fail.Count) { $fail | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
Write-Host 'PASS: realign-main-tree proof behaves'
exit 0
