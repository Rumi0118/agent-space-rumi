#requires -Version 5.1
# New bullet check: synology-git-backend-new-companion-connection-defaults.ps1
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*-RemoteHost*') { Write-Host "FAIL: README.md missing '-RemoteHost'"; $fail = $true }
if ($readmeText -notlike '*-Port*') { Write-Host "FAIL: README.md missing '-Port'"; $fail = $true }
if ($readmeText -notlike '*-SshUser*') { Write-Host "FAIL: README.md missing '-SshUser'"; $fail = $true }
if ($readmeText -notlike '*-SshKey*') { Write-Host "FAIL: README.md missing '-SshKey'"; $fail = $true }
if ($readmeText -notlike '*Windows*') { Write-Host "FAIL: README.md missing 'Windows'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
