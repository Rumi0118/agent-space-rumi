#requires -Version 5.1
# New bullet check: synology-git-backend-new-companion-stat-truncation-trap.ps1
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*--stat*') { Write-Host "FAIL: README.md missing '--stat'"; $fail = $true }
if ($readmeText -notlike '*--numstat*') { Write-Host "FAIL: README.md missing '--numstat'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
