#requires -Version 5.1
# New bullet check: the Co-Authored-By fallback is removed (README names the v2.11.3 change).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*Co-Authored-By: Claude Opus 4.7*') { Write-Host "FAIL: README.md missing 'Co-Authored-By: Claude Opus 4.7'"; $fail = $true }
if ($readmeText -notlike '*v2.11.3*') { Write-Host "FAIL: README.md missing 'v2.11.3'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
