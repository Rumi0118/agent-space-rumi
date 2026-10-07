#requires -Version 5.1
# New bullet check: README.md carries the v2.13.2 Resolve-LocalPath bullet.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
foreach ($n in @('v2.13.2','Resolve-LocalPath','local-path-normalizer','local-path-normalizer.tests.ps1','cygdrive')) {
    if ($readmeText -notlike "*$n*") { Write-Host "FAIL: README.md missing '$n'"; $fail = $true }
}
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
