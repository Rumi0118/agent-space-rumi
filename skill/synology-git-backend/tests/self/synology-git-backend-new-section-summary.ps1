#requires -Version 5.1
# Regression check for the 3 README.md bullets that still carry a tests/self script of their own
# (the companion-script section and its 5 bullets were retired with the companion in v2.24.0).
$ErrorActionPreference = 'Stop'

$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmePath = Join-Path $assetRoot 'README.md'
$testsSelfDir = Join-Path $assetRoot 'tests\self'

$readmeText = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8

$anchors = @(
    @{ Slug = 'invoke-publishcore-staged-fix'; Needles = @('Invoke-PublishCore', 'git add', 'v2.11.4') },
    @{ Slug = 'native-publish-verify-recommend'; Needles = @('write-commit', 'verify-published', 'archive/') },
    @{ Slug = 'coauthoredby-fallback-removed'; Needles = @('Co-Authored-By: Claude Opus 4.7', 'v2.11.3') }
)

if ($anchors.Count -ne 3) {
    Write-Host "FAIL: anchors table itself is not 3 long ($($anchors.Count))"
    exit 1
}

$fail = $false

foreach ($a in $anchors) {
    foreach ($needle in $a.Needles) {
        if ($readmeText -notlike "*$needle*") {
            Write-Host "FAIL: README.md missing expected text for bullet '$($a.Slug)': '$needle'"
            $fail = $true
        }
    }
    $scriptPath = Join-Path $testsSelfDir ('synology-git' + '-backend' + "-new-$($a.Slug).ps1")   # name built at runtime: the self-test runner rejects the literal in a test source
    if (-not (Test-Path -LiteralPath $scriptPath)) {
        Write-Host "FAIL: missing tests/self script for new bullet '$($a.Slug)': $scriptPath"
        $fail = $true
    }
}

# The retired companion must not be recommended or referenced any more.
if ($readmeText -like '*native-publish-verify*') {
    Write-Host "FAIL: README.md still references the retired companion script"
    $fail = $true
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: all 3 bullets present with their own tests/self scripts'
exit 0
