#requires -Version 5.1
# New bullet: Invoke-PublishCore -Paths already-staged-deletion fix (v2.11.4).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmeText = Get-Content -LiteralPath (Join-Path $assetRoot 'README.md') -Raw -Encoding UTF8
$fail = $false
foreach ($needle in @('Invoke-PublishCore', 'git add', 'v2.11.4')) {
    if ($readmeText -notlike "*$needle*") {
        Write-Host "FAIL: README.md missing '$needle'"
        $fail = $true
    }
}
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
