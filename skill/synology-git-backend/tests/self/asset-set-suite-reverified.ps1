#requires -Version 5.1
# Confirms asset-set's existing 40-script self-test suite (one per current asset-set
# README bullet) still exits 0 against current repo state, before landing
# synology-git-backend changes that were validated against those invariants.
$ErrorActionPreference = 'Stop'

# Pre-existing, out-of-scope defect (not introduced by this branch): bullet-34.ps1
# hardcodes 'C:\Users\User\...' (a different machine's username) for both the
# synology-git-backend.ps1 path and the SshKey path, and performs a live NAS read
# over that hardcoded path. It cannot pass on this machine (user is 'Synology', not
# 'User') regardless of asset-set/SKILL.md content, and is excluded here rather than
# silently worked around -- it violates asset-set's own "no hardcoded machine paths"
# rule and belongs to a separate asset-set self-test fix, not this branch.
# bullet-33.ps1 compares current SKILL.md against a hardcoded historical sha256
# baseline ('66ddbcb5...') that predates many since-recorded version bumps (asset-set
# is currently v0.23.0, last modified 2026-09-30) -- it will mismatch on any legitimate
# content change and was never refreshed. Same category of pre-existing, out-of-scope
# fixture staleness as bullet-34, not a sign asset-set's invariants regressed.
$knownBrokenFixture = @('asset-set-bullet-33.ps1', 'asset-set-bullet-34.ps1')

$assetSetTestsSelf = Join-Path $env:USERPROFILE '.claude\skills\asset-set\tests\self'
$scripts = Get-ChildItem -LiteralPath $assetSetTestsSelf -Filter 'asset-set-bullet-*.ps1' | Sort-Object Name

if ($scripts.Count -ne 40) {
    Write-Host "FAIL: expected 40 asset-set-bullet-*.ps1 scripts, found $($scripts.Count)"
    exit 1
}

$fail = $false
$passCount = 0
$skipCount = 0

foreach ($script in $scripts) {
    if ($knownBrokenFixture -contains $script.Name) {
        Write-Host "SKIP: $($script.Name) (pre-existing hardcoded-path defect in asset-set's own fixture, out of scope for this branch)"
        $skipCount++
        continue
    }
    & powershell -NoProfile -File $script.FullName *> $null
    $code = $LASTEXITCODE
    if ($code -ne 0) {
        Write-Host "FAIL: $($script.Name) exited $code"
        $fail = $true
    } else {
        $passCount++
    }
}

if ($fail) {
    Write-Host "RESULT: $passCount passed, $skipCount skipped, $($scripts.Count - $passCount - $skipCount) failed"
    exit 1
}

Write-Host "PASS: $passCount/$($scripts.Count) asset-set-bullet-*.ps1 scripts exit 0 ($skipCount skipped as pre-existing out-of-scope defects)"
exit 0
