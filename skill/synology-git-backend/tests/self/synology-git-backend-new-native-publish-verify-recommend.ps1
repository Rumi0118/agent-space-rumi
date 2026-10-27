#requires -Version 5.1
# Bullet check: the single-file publish path is write-commit + verify-published; the parallel companion script is
# retired (moved to archive/) and README.md no longer recommends it (SPEC section 2 item 1, Contract AC13).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
if ($readmeText -like '*native-publish-verify*') { Write-Host "FAIL: README.md still references the retired companion script"; $fail = $true }
if ($readmeText -notlike '*write-commit*') { Write-Host "FAIL: README.md missing 'write-commit'"; $fail = $true }
if ($readmeText -notlike '*verify-published*') { Write-Host "FAIL: README.md missing 'verify-published'"; $fail = $true }
if ($readmeText -notlike '*archive/*') { Write-Host "FAIL: README.md does not say the companion moved to archive/"; $fail = $true }
if (Test-Path -LiteralPath (Join-Path $assetRoot 'native-publish-verify.ps1')) { Write-Host "FAIL: the retired script still sits in the skill root"; $fail = $true }
$arch = Join-Path (Join-Path $assetRoot 'archive') 'native-publish-verify.ps1'
if (-not (Test-Path -LiteralPath $arch)) { Write-Host "FAIL: archive/native-publish-verify.ps1 missing"; $fail = $true }
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
