# guided-messages.tests.ps1
# Mode: Live
# SPEC-8.8  result format, error codes and exit codes; caller errors carry an example and a next step (v2.39.0), no new blocking.
# Scenarios (every one fails before any NAS change; RemoteRoot is a disposable path that is never created):
#   G1  write -LocalFile with ${ or $( in the path -> PRECONDITION_REFUSED, exit 2, output has "unexpanded shell variable" and "Example: -LocalFile"
#   G2  write -LocalFile plain missing path        -> PRECONDITION_REFUSED, exit 2, output has no "unexpanded shell variable"
#   G3  sync-local-clone without -LocalRepo / without -Commit -> ARGUMENT_INVALID, exit 2, output has "Example:"
#   G4  bundle-branch -BranchName master            -> ARGUMENT_INVALID, exit 2, output has "master@" example
# Usage: powershell -NoProfile -File tests\guided-messages.tests.ps1
# Exit 0 = all GREEN. ASCII only on purpose.
param([string]$Only='all')
$ErrorActionPreference = 'Stop'

$sgbAuditLog = Join-Path ([IO.Path]::GetTempPath()) "sgb-gm-audit-$PID.log"
$skillRoot  = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $skillRoot 'synology-git-backend.ps1'
$RemoteHost = 'rumi725p.synology.me'
$Port = 23231
$SshUser = 'root'
$SshKey = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$work = "/tmp/sgb-gm-$ts/sgb-gm-$ts"
$script:failures = New-Object System.Collections.Generic.List[string]

function Assert-True([bool]$Cond, [string]$Note) {
    if (-not $Cond) { $script:failures.Add($Note) | Out-Null }
}

function Invoke-Backend([string[]]$Extra) {
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -RemoteHost $RemoteHost -Port $Port -SshUser $SshUser -SshKey $SshKey -RemoteRoot $work -AuditLogPath $sgbAuditLog @Extra 2>&1
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev }
    return [pscustomobject]@{ Code = $code; Out = (@($o | ForEach-Object { "$_" }) -join "`n") }
}

function Get-Tail([string]$s) { if ($s.Length -gt 400) { return $s.Substring($s.Length - 400) } else { return $s } }

try {
    # G1
    foreach ($p in @('C:/tmp/no-such-dir/${ITEM}/x.md', 'C:/tmp/no-such-dir/$(pwd)/x.md')) {
        $r = Invoke-Backend @('-Action', 'write', '-RemotePath', 'x.md', '-LocalFile', $p, '-Message', 'test')
        Assert-True ($r.Code -eq 2) "G1 exit 2 for '$p' (got $($r.Code))"
        Assert-True ($r.Out -match 'PRECONDITION_REFUSED') "G1 code PRECONDITION_REFUSED for '$p': $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'unexpanded shell variable') "G1 hint text for '$p': $(Get-Tail $r.Out)"
        Assert-True ($r.Out -match 'Example: -LocalFile') "G1 example for '$p': $(Get-Tail $r.Out)"
    }
    # G2
    $r = Invoke-Backend @('-Action', 'write', '-RemotePath', 'x.md', '-LocalFile', 'C:/tmp/no-such-dir/plain-absent.md', '-Message', 'test')
    Assert-True ($r.Code -eq 2) "G2 exit 2 (got $($r.Code))"
    Assert-True ($r.Out -match 'PRECONDITION_REFUSED') "G2 code PRECONDITION_REFUSED: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -notmatch 'unexpanded shell variable') "G2 no hint for a plain path: $(Get-Tail $r.Out)"
    # G3
    $r = Invoke-Backend @('-Action', 'sync-local-clone', '-Commit', '0123456789abcdef0123456789abcdef01234567')
    Assert-True ($r.Code -eq 2) "G3a exit 2 (got $($r.Code))"
    Assert-True ($r.Out -match 'ARGUMENT_INVALID') "G3a code ARGUMENT_INVALID: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'Example:') "G3a example: $(Get-Tail $r.Out)"
    $r = Invoke-Backend @('-Action', 'sync-local-clone', '-LocalRepo', 'C:/tmp/no-such-clone')
    Assert-True ($r.Code -eq 2) "G3b exit 2 (got $($r.Code))"
    Assert-True ($r.Out -match 'ARGUMENT_INVALID') "G3b code ARGUMENT_INVALID: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'Example:') "G3b example: $(Get-Tail $r.Out)"
    # G4
    $r = Invoke-Backend @('-Action', 'bundle-branch', '-BranchName', 'master')
    Assert-True ($r.Code -eq 2) "G4 exit 2 (got $($r.Code))"
    Assert-True ($r.Out -match 'ARGUMENT_INVALID') "G4 code ARGUMENT_INVALID: $(Get-Tail $r.Out)"
    Assert-True ($r.Out -match 'master@') "G4 example: $(Get-Tail $r.Out)"
} catch {
    $script:failures.Add("unexpected exception: $($_.Exception.Message)") | Out-Null
}

if ($script:failures.Count -gt 0) {
    foreach ($f in $script:failures) { Write-Output "ASSERT: $f" }
    Write-Output "FAIL: $($script:failures.Count) assertion(s)"
    exit 1
}
Write-Output 'GREEN: all scenarios passed'
exit 0
