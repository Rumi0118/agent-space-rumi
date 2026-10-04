#requires -Version 5.1
# Regression check: synology-agent-script.ps1's header version comment and its
# 'describe' action's JSON version field both read v1.3.2. Portable: resolves
# the script path via $PSScriptRoot rather than a hardcoded machine path.
# Supersedes script-version-v1-3-1.ps1 (same per-version landing check, bumped).
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
if (-not (Test-Path -LiteralPath $scriptPath)) {
    Write-Host "[FAIL] 1 issue(s):"
    Write-Host "  - synology-agent-script.ps1 missing: $scriptPath"
    exit 1
}

$lines = Get-Content -LiteralPath $scriptPath
$failures = @()

if ($lines[0] -notmatch 'synology-agent-script\.ps1\s+v1\.3\.2') {
    $failures += "header version comment (line 1) is not v1.3.2 -- got: $($lines[0])"
}

$describeVersionLine = $lines | Where-Object { $_ -match "version\s*=\s*'v[\d.]+'" } | Select-Object -First 1
if (-not $describeVersionLine) {
    $failures += "could not locate describe action's version = '...' line"
} elseif ($describeVersionLine -notmatch "version\s*=\s*'v1\.3\.2'") {
    $failures += "describe action's version field is not v1.3.2 -- got: $describeVersionLine"
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] script-version-v1-3-2"
exit 0
