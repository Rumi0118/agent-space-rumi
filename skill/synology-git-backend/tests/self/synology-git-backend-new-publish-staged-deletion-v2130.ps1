#requires -Version 5.1
# New bullet check: README.md carries the v2.13.0 publish staged-deletion bullet.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
foreach ($n in @('v2.13.0','Invoke-PublishCore','git add','v2.11.4','publish-staged-deletion.tests.ps1','remove-commit')) {
    if ($readmeText -notlike "*$n*") { Write-Host "FAIL: README.md missing '$n'"; $fail = $true }
}
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
