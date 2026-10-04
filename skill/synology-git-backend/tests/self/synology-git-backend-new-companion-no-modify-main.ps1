#requires -Version 5.1
# New bullet check: synology-git-backend-new-companion-no-modify-main.ps1
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*write/publish/write-commit/remove-commit*') { Write-Host "FAIL: README.md missing 'write/publish/write-commit/remove-commit'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
