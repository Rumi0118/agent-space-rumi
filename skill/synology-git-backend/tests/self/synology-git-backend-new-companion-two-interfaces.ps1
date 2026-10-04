#requires -Version 5.1
# New bullet check: synology-git-backend-new-companion-two-interfaces.ps1
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*write-verify-publish*') { Write-Host "FAIL: README.md missing 'write-verify-publish'"; $fail = $true }
if ($readmeText -notlike '*verify-publish*') { Write-Host "FAIL: README.md missing 'verify-publish'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
