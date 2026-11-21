#requires -Version 5.1
# git-sync-upload-ahead takes -BaseCommit from the local origin/<branch>. When the clone's origin is the NAS main tree, that ref is only
# the main tree's copy of upstream and can lag it (v1.3.9). The wrapper must compare the base with the real upstream tip reported by the
# NAS leg (nas-rev-sync upstream_sha) and refuse with MAIN TREE LAGS UPSTREAM plus the merge-ff remedy; an unobtainable tip fails closed.
# Offline: the decision function is pulled out of the wrapper source by AST and run with hand-made NAS-leg tables; the wiring is an AST check.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
if (-not (Test-Path -LiteralPath $src)) { Write-Host 'FAIL: wrapper script missing'; exit 1 }
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
$fail = @()
function FindFn([string]$name) { return $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }, $true) }

$assertFn = FindFn 'Assert-UploadBaseIsRealTip'
if (-not $assertFn) { $fail += 'Assert-UploadBaseIsRealTip not found in the wrapper' }
else {
    # v1.8.0: the throw sites go through Stop-UploadPrecheck (record, then throw); the record call is not under test here
    function Stop-UploadPrecheck { param([string]$Code, [string]$Message) throw $Message }
    Invoke-Expression $assertFn.Extent.Text
    $tip1 = 'a' * 40; $tip2 = 'b' * 40
    function Try-Assert($base, $nas) {
        try { Assert-UploadBaseIsRealTip -BaseCommit $base -Branch 'master' -NasLeg $nas; return [pscustomobject]@{ Ok = $true; Err = '' } }
        catch { return [pscustomobject]@{ Ok = $false; Err = $_.Exception.Message } }
    }
    # 1. base equals the real upstream tip: allowed
    $r = Try-Assert $tip1 ([ordered]@{ reachable = $true; head_sha = $tip1; upstream_sha = $tip1 })
    if (-not $r.Ok) { $fail += "equal: expected allowed, got [$($r.Err)]" }
    # 2. the main tree (and so origin/<branch>) lags the real tip: refuse with the marker and the remedy
    $r = Try-Assert $tip1 ([ordered]@{ reachable = $true; head_sha = $tip1; upstream_sha = $tip2 })
    if ($r.Ok) { $fail += 'lagging: a base behind the real upstream tip was allowed' }
    if ($r.Err -notmatch 'MAIN TREE LAGS UPSTREAM') { $fail += "lagging: missing marker MAIN TREE LAGS UPSTREAM: [$($r.Err)]" }
    if ($r.Err -notmatch 'merge-ff -BranchName origin/master') { $fail += "lagging: missing remedy merge-ff -BranchName origin/master: [$($r.Err)]" }
    if ($r.Err -notmatch [regex]::Escape($tip2)) { $fail += 'lagging: the real upstream tip is not named' }
    # 3. the main tree is current but the local origin ref is behind it: refuse, the marker for a lagging main tree must not appear
    $r = Try-Assert $tip1 ([ordered]@{ reachable = $true; head_sha = $tip2; upstream_sha = $tip2 })
    if ($r.Ok) { $fail += 'stale local ref: a base behind the main tree was allowed' }
    if ($r.Err -match 'MAIN TREE LAGS UPSTREAM') { $fail += "stale local ref: wrong marker: [$($r.Err)]" }
    # 4. the NAS leg could not be read: fail closed with the unverifiable text (code points: the source stays ASCII)
    $unverifiable = [string]([char]0x4E0A) + [char]0x6E38 + [char]0x7121 + [char]0x6CD5 + [char]0x9A57 + [char]0x8B49
    $r = Try-Assert $tip1 ([ordered]@{ reachable = $false; head_sha = ''; upstream_sha = '' })
    if ($r.Ok) { $fail += 'unreachable: allowed' }
    if ($r.Err -notmatch [regex]::Escape($unverifiable)) { $fail += "unreachable: missing the unverifiable text: [$($r.Err)]" }
    # 5. reachable but no upstream sha (an older backend, or an unreadable upstream): fail closed too
    foreach ($bad in @('', 'not-a-sha')) {
        $r = Try-Assert $tip1 ([ordered]@{ reachable = $true; head_sha = $tip1; upstream_sha = $bad })
        if ($r.Ok) { $fail += "no upstream sha [$bad]: allowed" }
        if ($r.Err -notmatch [regex]::Escape($unverifiable)) { $fail += "no upstream sha [$bad]: missing the unverifiable text: [$($r.Err)]" }
    }
}

# the NAS leg carries upstream_sha (read from the backend's nas-rev-sync result)
$leg = FindFn 'Get-NasLeg'
if (-not $leg) { $fail += 'Get-NasLeg not found' }
elseif ($leg.Extent.Text -notmatch 'upstream_sha') { $fail += 'Get-NasLeg does not carry upstream_sha' }

# wiring: Do-GitSyncUploadAhead reads the NAS leg and checks the base before the backend call
$up = FindFn 'Do-GitSyncUploadAhead'
if (-not $up) { $fail += 'Do-GitSyncUploadAhead not found' }
else {
    $body = $up.Body.Extent.Text
    $iLeg = $body.IndexOf('Get-NasLeg'); $iChk = $body.IndexOf('Assert-UploadBaseIsRealTip'); $iBackend = $body.IndexOf('Invoke-Backend $backendArgs')
    if ($iLeg -lt 0) { $fail += 'wiring: Do-GitSyncUploadAhead never calls Get-NasLeg' }
    if ($iChk -lt 0) { $fail += 'wiring: Do-GitSyncUploadAhead never calls Assert-UploadBaseIsRealTip' }
    if ($iBackend -lt 0) { $fail += 'wiring: the backend upload call was not found' }
    if ($iChk -ge 0 -and $iBackend -ge 0 -and $iChk -gt $iBackend) { $fail += 'wiring: the base check runs after the upload call' }
}
if ($fail.Count) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
Write-Host 'PASS'
exit 0
