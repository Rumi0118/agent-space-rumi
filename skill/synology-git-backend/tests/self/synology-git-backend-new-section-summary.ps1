#requires -Version 5.1
# Regression check for the 8 brand-new README.md bullets introduced by this landing
# (3 in the main list, 5 in the new "native-publish-verify.ps1" section), and that
# each has its own tests/self script.
$ErrorActionPreference = 'Stop'

$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmePath = Join-Path $assetRoot 'README.md'
$testsSelfDir = Join-Path $assetRoot 'tests\self'

$readmeText = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8

$anchors = @(
    @{ Slug = 'invoke-publishcore-staged-fix'; Needles = @('Invoke-PublishCore', 'git add', 'v2.11.4') },
    @{ Slug = 'native-publish-verify-recommend'; Needles = @('native-publish-verify.ps1', 'write-verify-publish') },
    @{ Slug = 'coauthoredby-fallback-removed'; Needles = @('Co-Authored-By: Claude Opus 4.7', 'v2.11.3') },
    @{ Slug = 'companion-no-modify-main'; Needles = @('write/publish/write-commit/remove-commit') },
    @{ Slug = 'companion-two-interfaces'; Needles = @('write-verify-publish', 'verify-publish') },
    @{ Slug = 'companion-stat-truncation-trap'; Needles = @('--stat', '--numstat') },
    @{ Slug = 'companion-connection-defaults'; Needles = @('-RemoteHost', '-Port', '-SshUser', '-SshKey', 'Windows') },
    @{ Slug = 'companion-contract-plan-pointer'; Needles = @('todo-native-ssh-postpublish-verify-script-20261001.md') }
)

if ($anchors.Count -ne 8) {
    Write-Host "FAIL: anchors table itself is not 8 long ($($anchors.Count))"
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
    $scriptPath = Join-Path $testsSelfDir "synology-git-backend-new-$($a.Slug).ps1"
    if (-not (Test-Path -LiteralPath $scriptPath)) {
        Write-Host "FAIL: missing tests/self script for new bullet '$($a.Slug)': $scriptPath"
        $fail = $true
    }
}

# Section heading sanity: the companion-script section itself exists.
if ($readmeText -notlike '*native-publish-verify.ps1*companion script*' -and $readmeText -notlike '*companion script*native-publish-verify.ps1*') {
    Write-Host "FAIL: README.md missing native-publish-verify.ps1 companion-script section heading"
    $fail = $true
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: all 8 new bullets present with their own tests/self scripts'
exit 0
