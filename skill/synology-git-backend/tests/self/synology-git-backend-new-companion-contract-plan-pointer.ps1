#requires -Version 5.1
# New bullet check: synology-git-backend-new-companion-contract-plan-pointer.ps1
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -notlike '*todo-native-ssh-postpublish-verify-script-20261001.md*') { Write-Host "FAIL: README.md missing 'todo-native-ssh-postpublish-verify-script-20261001.md'"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
