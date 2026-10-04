#requires -Version 5.1
# Regression check: Get-SyncClassification returns NAS_UNREACHABLE when the NAS leg
# is unreachable (and neither leg is dirty), and DIRTY still wins when either leg is
# dirty even if the NAS leg is unreachable. Portable: resolves the script path via
# $PSScriptRoot rather than a hardcoded machine path.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
. $scriptPath -Action describe | Out-Null

$failures = @()

function Assert-Classification {
    param($Local, $Nas, [string]$Expected, [string]$Label)
    $got = Get-SyncClassification -Local $Local -Nas $Nas
    if ($got -ne $Expected) {
        $script:failures += "${Label}: expected $Expected, got $got"
    }
}

Assert-Classification `
    @{ has_clone = $true; dirty = $false; ahead = 0; behind = 0 } `
    @{ dirty = $false; reachable = $false } `
    'NAS_UNREACHABLE' 'nas-unreachable-ignores-ahead-behind'

Assert-Classification `
    @{ has_clone = $true; dirty = $false; ahead = 3; behind = 5 } `
    @{ dirty = $false; reachable = $false } `
    'NAS_UNREACHABLE' 'nas-unreachable-regardless-of-ahead-behind-values'

Assert-Classification `
    @{ has_clone = $true; dirty = $true; ahead = 0; behind = 0 } `
    @{ dirty = $false; reachable = $false } `
    'DIRTY' 'local-dirty-wins-over-unreachable'

Assert-Classification `
    @{ has_clone = $true; dirty = $false; ahead = 0; behind = 0 } `
    @{ dirty = $true; reachable = $false } `
    'DIRTY' 'nas-dirty-wins-over-unreachable'

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] nas-unreachable-classification"
exit 0
