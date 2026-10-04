#requires -Version 5.1
# Regression check: the files touched/created by the NAS_UNREACHABLE fix contain
# no non-ASCII bytes, and the new tests/self/ scripts resolve their own script
# directory via $PSScriptRoot rather than a hardcoded absolute machine path.
$ErrorActionPreference = 'Stop'

$assetRoot = Join-Path $PSScriptRoot '..\..'
$targets = @(
    (Join-Path $assetRoot 'script\synology-agent-script.ps1'),
    (Join-Path $assetRoot 'tests\git-sync-status.tests.ps1'),
    (Join-Path $assetRoot 'tests\self\nas-unreachable-classification.ps1'),
    (Join-Path $assetRoot 'tests\self\skill-md-seven-classifications.ps1'),
    (Join-Path $assetRoot 'tests\self\script-version-v1-3-1.ps1'),
    (Join-Path $PSScriptRoot 'ps1-ascii-and-portability.ps1')
)
$selfTestsNeedingPSScriptRoot = @(
    (Join-Path $assetRoot 'tests\self\nas-unreachable-classification.ps1'),
    (Join-Path $assetRoot 'tests\self\skill-md-seven-classifications.ps1'),
    (Join-Path $assetRoot 'tests\self\script-version-v1-3-1.ps1')
)

$failures = @()

foreach ($t in $targets) {
    if (-not (Test-Path -LiteralPath $t)) {
        $failures += "target file missing: $t"
        continue
    }
    $content = Get-Content -Raw -LiteralPath $t
    if ($content -match '[^\x00-\x7F]') {
        $failures += "non-ASCII byte found in: $t"
    }
}

foreach ($t in $selfTestsNeedingPSScriptRoot) {
    if (-not (Test-Path -LiteralPath $t)) { continue }
    $content = Get-Content -Raw -LiteralPath $t
    if ($content -notmatch '\$PSScriptRoot') {
        $failures += "does not resolve its path via `$PSScriptRoot: $t"
    }
    if ($content -match 'C:\\\\Users\\\\[A-Za-z0-9_]+\\\\') {
        $failures += "hardcoded absolute machine path found in: $t"
    }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] ps1-ascii-and-portability"
exit 0
