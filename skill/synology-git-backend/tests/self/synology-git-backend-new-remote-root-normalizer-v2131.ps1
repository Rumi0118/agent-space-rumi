#requires -Version 5.1
# New bullet check: README.md carries the v2.13.1 Resolve-RemoteRoot bullet.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
foreach ($n in @('v2.13.1','Resolve-RemoteRoot','remote-root-normalizer','fail-closed','//tmp','remote-root-normalizer.tests.ps1')) {
    if ($readmeText -notlike "*$n*") { Write-Host "FAIL: README.md missing '$n'"; $fail = $true }
}
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
