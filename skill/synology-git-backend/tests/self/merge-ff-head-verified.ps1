#requires -Version 5.1
# merge-ff verifies that HEAD really landed on the target (v2.25.0): after `merge --ff-only` it reads HEAD back and fails
# (no OK line) when HEAD is not the target. The success text says the NAS main tree was fast-forwarded and the local clone
# is untouched. Decided with a stub runner whose merge reports success without moving HEAD. Local temp repos only.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$helper = Join-Path $assetRoot 'upstream-baseline.ps1'
if (-not (Test-Path -LiteralPath $helper)) { Write-Host 'FAIL: upstream-baseline.ps1 missing'; exit 1 }
. $helper
$fail = @()
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sgbmf-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
function G([string]$repo, [string[]]$a) {
    $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $o = & git -C $repo -c user.name=t -c user.email=t@t -c core.autocrlf=false -c init.defaultBranch=master @a 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $prev
    return [pscustomobject]@{ Code = $code; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}
function Commit([string]$repo, [string]$name) { [IO.File]::WriteAllText((Join-Path $repo $name), $name, $utf8); [void](G $repo @('add', '-A')); [void](G $repo @('commit', '-q', '-m', $name)) }
function Fresh([string]$name) {
    $r = Join-Path $tmp $name
    New-Item -ItemType Directory -Force -Path $r | Out-Null
    [void](G $r @('init', '-q')); Commit $r 'c1'
    [void](G $r @('branch', 'target')); [void](G $r @('checkout', '-q', 'target')); Commit $r 'c2'; [void](G $r @('checkout', '-q', 'master'))
    return $r
}
try {
    # 1. a merge that reports success but leaves HEAD where it was: the action fails and prints no OK line
    $a = Fresh 'stub'
    $targetSha = (G $a @('rev-parse', 'target')).Out.Trim()
    $stub = { param($x) if ($x[0] -eq 'merge') { return [pscustomobject]@{ Code = 0; Out = 'Already up to date.' } } G $a $x }.GetNewClosure()
    $threw = $false; $msg = ''; $out = ''
    try { $out = Invoke-FastForwardVerified -RunGit $stub -Branch master -TargetSha $targetSha } catch { $threw = $true; $msg = $_.Exception.Message }
    if (-not $threw) { $fail += "stub: HEAD did not move but no failure was raised: [$out]" }
    if ($msg -notmatch 'HEAD' -or $msg -notmatch [regex]::Escape($targetSha)) { $fail += "stub: failure does not name HEAD and the target sha: [$msg]" }
    if ($out -match '^OK') { $fail += 'stub: an OK line was produced' }

    # 2. a real fast-forward: OK, HEAD is the target, the text says the NAS main tree moved and the clone needs a refresh
    $b = Fresh 'real'
    $tb = (G $b @('rev-parse', 'target')).Out.Trim()
    $real = { param($x) G $b $x }.GetNewClosure()
    $ok = Invoke-FastForwardVerified -RunGit $real -Branch master -TargetSha $tb
    if ((G $b @('rev-parse', 'HEAD')).Out.Trim() -ne $tb) { $fail += 'real: HEAD is not the target after the fast-forward' }
    if ($ok -notmatch '^OK merge-ff') { $fail += "real: success text does not start with OK merge-ff: [$ok]" }
    if ($ok -notmatch 'NAS main tree was fast-forwarded') { $fail += "real: success text does not say the NAS main tree was fast-forwarded: [$ok]" }
    if ($ok -notmatch ('git fet' + 'ch origin')) { $fail += "real: success text does not tell the local clone to refresh origin: [$ok]" }

    # 3. a merge that exits non-zero is a failure too
    $c = Fresh 'refuse'
    [void](G $c @('checkout', '-q', '-b', 'other')); Commit $c 'c3'; [void](G $c @('checkout', '-q', 'master')); Commit $c 'c4'
    $diverged = (G $c @('rev-parse', 'other')).Out.Trim()
    $rc = { param($x) G $c $x }.GetNewClosure()
    $threw3 = $false
    try { [void](Invoke-FastForwardVerified -RunGit $rc -Branch master -TargetSha $diverged) } catch { $threw3 = $true }
    if (-not $threw3) { $fail += 'refuse: a non-fast-forward merge did not fail' }

    # 4. the main entry uses it (the remote runner cannot run here)
    $tool = 'synology-git-' + 'backend'
    $src = Get-Content -LiteralPath (Join-Path $assetRoot ($tool + '.ps1')) -Raw -Encoding UTF8
    $blk = [regex]::Match($src, "(?s)'merge-ff' \{.*?'delete-branch' \{")
    if (-not $blk.Success -or $blk.Value -notmatch 'Invoke-FastForwardVerified') { $fail += 'wiring: the merge-ff action block does not call Invoke-FastForwardVerified' }
} catch {
    $fail += "test error: $($_.Exception.Message)"
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
if ($fail.Count -gt 0) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
Write-Host 'GREEN: merge-ff reads HEAD back after --ff-only, fails when HEAD is not the target, and says the NAS main tree moved'
exit 0
