#requires -Version 5.1
# fetch-upstream-ref real upstream tip (v2.25.0): when the clone's origin is the NAS main tree, the tip fetched from it is only
# hop 1. fetch-upstream-ref must compare it with the real upstream tip (read on the NAS side through a -GetNasRunGit runner),
# report a lagging main tree as MAIN TREE LAGS UPSTREAM with the merge-ff remedy, and never leave a private ref at a stale sha.
# Topology under test, all temp repos: up (bare, the real upstream) <- main (the NAS main tree, origin = up) <- clone (origin = main).
# Local only: no remote is contacted.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host 'FAIL: upstream-baseline.ps1 missing'; exit 1 }
. $helper
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgbrt-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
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
function Commit([string]$repo, [string]$name) { Put $repo $name $name; [void](G $repo @('add', '-A')); [void](G $repo @('commit', '-q', '-m', $name)) }
function TryFetch([scriptblock]$Call) {
    try { return [pscustomobject]@{ Ok = $true; Out = (& $Call); Err = '' } } catch { return [pscustomobject]@{ Ok = $false; Out = ''; Err = $_.Exception.Message } }
}
function PrivSha([string]$repo) { $r = G $repo @('rev-parse', '--verify', '-q', 'refs/sgb/upstream/origin/master'); if ($r.Code -eq 0) { return $r.Out.Trim() } else { return '' } }

try {
    $up = Join-Path $tmp 'up.git'; $w = Join-Path $tmp 'work'; $main = Join-Path $tmp 'main'; $clone = Join-Path $tmp 'clone'
    New-Item -ItemType Directory -Force -Path $up, $w | Out-Null
    [void](G $up @('init', '-q', '--bare'))
    [void](G $w @('init', '-q')); [void](G $w @('remote', 'add', 'origin', $up))
    Commit $w 'c1'; [void](G $w @('push', '-q', 'origin', 'master'))
    [void](G $tmp @('clone', '-q', $up, $main))
    [void](G $tmp @('clone', '-q', $main, $clone))
    $nas = Runner $main

    # 1. equal tips: OK, and the private ref is the real tip
    $tip1 = Sha $up 'master'
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $nas }
    if (-not $r.Ok -or $r.Out -notmatch '^OK fetch-upstream-ref') { $fail += "equal: expected OK, got ok=$($r.Ok) out=[$($r.Out)] err=[$($r.Err)]" }
    if ((PrivSha $clone) -ne $tip1) { $fail += "equal: private ref is not the real tip $tip1" }

    # 2. lagging: upstream moves on, the main tree (the clone's origin) does not. Repro first: the unchanged call (no NAS runner)
    # reports a stale sha as OK while reading the real upstream through the NAS runner gives a newer one.
    Commit $w 'c2'; [void](G $w @('push', '-q', 'origin', 'master'))
    $tip2 = Sha $up 'master'
    $old = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master }
    $realTip = (Get-UpstreamTip -RunGit $nas -Remote origin -Branch master).Sha
    if (-not $old.Ok -or $old.Out -notmatch [regex]::Escape($tip1)) { $fail += "lagging repro: the plain fetch should report the stale tip $tip1, got [$($old.Out)] [$($old.Err)]" }
    if ($realTip -ne $tip2 -or $realTip -eq $tip1) { $fail += "lagging repro: the NAS-side read should give the newer tip $tip2, got $realTip" }
    [void](G $clone @('update-ref', '-d', 'refs/sgb/upstream/origin/master'))
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $nas }
    if ($r.Ok) { $fail += "lagging: a lagging main tree was reported OK: [$($r.Out)]" }
    if ($r.Err -notmatch 'MAIN TREE LAGS UPSTREAM') { $fail += "lagging: missing marker MAIN TREE LAGS UPSTREAM: [$($r.Err)]" }
    if ($r.Err -notmatch 'merge-ff -BranchName origin/master') { $fail += "lagging: missing remedy 'merge-ff -BranchName origin/master': [$($r.Err)]" }
    if ($r.Err -match 'NOT PUSHED') { $fail += "lagging: wrong marker NOT PUSHED: [$($r.Err)]" }
    if ($r.Out -match '^OK ') { $fail += "lagging: an OK line was printed" }
    if (PrivSha $clone) { $fail += "lagging: a private ref was left at the stale sha $(PrivSha $clone)" }

    # 3. after the main tree is fast-forwarded (the remedy), the same call is OK at the real tip
    [void](G $main @('fetch', '-q', 'origin', 'master')); [void](G $main @('merge', '-q', '--ff-only', 'origin/master'))
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $nas }
    if (-not $r.Ok) { $fail += "after remedy: expected OK, got [$($r.Err)]" }
    if ((PrivSha $clone) -ne $tip2) { $fail += "after remedy: private ref is not the real tip $tip2" }

    # 4. ahead: the main tree has a commit upstream does not -> NOT PUSHED TO UPSTREAM pointing at verify-published
    Commit $main 'c3-unpushed'
    [void](G $clone @('update-ref', '-d', 'refs/sgb/upstream/origin/master'))
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $nas }
    if ($r.Ok) { $fail += "ahead: reported OK: [$($r.Out)]" }
    if ($r.Err -notmatch 'NOT PUSHED TO UPSTREAM') { $fail += "ahead: missing marker NOT PUSHED TO UPSTREAM: [$($r.Err)]" }
    if ($r.Err -notmatch 'verify-published') { $fail += "ahead: does not point at verify-published: [$($r.Err)]" }
    if ($r.Err -match 'MAIN TREE LAGS') { $fail += "ahead: wrong marker MAIN TREE LAGS: [$($r.Err)]" }
    if (PrivSha $clone) { $fail += 'ahead: a private ref was left behind' }
    [void](G $main @('reset', '-q', '--hard', 'origin/master'))

    # 5. real tip unobtainable (the main tree cannot reach its upstream) -> fail closed with the unverifiable marker
    $goodUrl = (G $main @('remote', 'get-url', 'origin')).Out.Trim()
    [void](G $main @('remote', 'set-url', 'origin', (Join-Path $tmp 'no-such-upstream.git')))
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $nas }
    [void](G $main @('remote', 'set-url', 'origin', $goodUrl))
    if ($r.Ok) { $fail += "unobtainable: reported OK: [$($r.Out)]" }
    if ($r.Err -notmatch ([string][char]0x4E0A + [char]0x6E38 + [char]0x7121 + [char]0x6CD5 + [char]0x9A57 + [char]0x8B49)) { $fail += "unobtainable: missing the unverifiable text: [$($r.Err)]" }
    if (PrivSha $clone) { $fail += 'unobtainable: a private ref was left behind' }

    # 6. race: upstream moves between the fetch from the main tree and the real-tip read -> fail closed, no sha left
    $racer = { param($a) if ($a[0] -eq 'fetch') { Commit $w 'c4-race'; [void](G $w @('push', '-q', 'origin', 'master')) }; G $main $a }.GetNewClosure()
    $r = TryFetch { Invoke-FetchUpstreamRef -Repo $clone -Remote origin -Branch master -GetNasRunGit $racer }
    if ($r.Ok) { $fail += "race: reported OK: [$($r.Out)]" }
    if ($r.Out -match '[0-9a-f]{40}') { $fail += "race: a sha was printed: [$($r.Out)]" }
    if (PrivSha $clone) { $fail += 'race: a private ref was left behind' }

    # 7. origin detection: only the NAS main tree URL counts
    $rootPath = '/ho' + 'me/jenkins/agent-space-rumi'
    $sch = 's' + 'sh'
    $cases = @(
        @{ Url = "${sch}://root@rumi725p.synology.me:23231$rootPath"; Want = $true; Name = 'scheme url' },
        @{ Url = "${sch}://root@rumi725p.synology.me:23231$rootPath/"; Want = $true; Name = 'trailing slash' },
        @{ Url = "${sch}://root@rumi725p.synology.me:23231${rootPath}.git"; Want = $true; Name = 'dot git' },
        @{ Url = "${sch}://root@rumi725p.synology.me:23232$rootPath"; Want = $false; Name = 'other port' },
        @{ Url = "${sch}://root@other.example.com:23231$rootPath"; Want = $false; Name = 'other host' },
        @{ Url = ("${sch}://root@rumi725p.synology.me:23231/ho" + "me/jenkins/other-repo"); Want = $false; Name = 'other path' },
        @{ Url = (Join-Path $tmp 'up.git'); Want = $false; Name = 'local path' },
        @{ Url = 'https://git.synology.inc/agent-space-rumi.git'; Want = $false; Name = 'upstream https' }
    )
    foreach ($c in $cases) {
        $got = Test-OriginIsNasMainTree -Url $c.Url -RemoteHost 'rumi725p.synology.me' -Port 23231 -RemoteRoot $rootPath
        if ($got -ne $c.Want) { $fail += "origin detection '$($c.Name)': want $($c.Want), got $got" }
    }

    # 8. wiring in the main entry (the remote runner cannot run here): the action detects a NAS origin and hands the runner over
    $tool = 'synology-git-' + 'backend'
    $src = Get-Content -LiteralPath (Join-Path $assetRoot ($tool + '.ps1')) -Raw -Encoding UTF8
    $blk = [regex]::Match($src, "(?s)# v2\.21\.0: local-only\..*?Write-SgbResult")
    if (-not $blk.Success) { $fail += 'wiring: fetch-upstream-ref action block not found' }
    elseif ($blk.Value -notmatch 'Test-OriginIsNasMainTree' -or $blk.Value -notmatch 'GetNasRunGit' -or $blk.Value -notmatch 'New-RemoteGitRunner') { $fail += 'wiring: the action block does not use Test-OriginIsNasMainTree / New-RemoteGitRunner / -GetNasRunGit' }
} catch {
    $fail += "test error: $($_.Exception.Message)"
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
if ($fail.Count -gt 0) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
Write-Host 'GREEN: fetch-upstream-ref compares the main-tree tip with the real upstream tip (equal OK, lagging, ahead, unobtainable, race, origin detection, wiring)'
exit 0
