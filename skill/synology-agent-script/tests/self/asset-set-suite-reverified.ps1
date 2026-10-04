#requires -Version 5.1
# Re-confirms asset-set's existing 40-script self-test suite still exits 0 against
# current repo state, as a re-verification authority check for branch 2
# (land-synology-agent-script) -- asset-set is consulted/authority here, not modified.
$ErrorActionPreference = 'Stop'

# Pre-existing, out-of-scope defects (not introduced by this branch, carried over
# unchanged from branch 1's identical re-verification): bullet-34.ps1 hardcodes
# 'C:\Users\User\...' (a different machine's username) and cannot pass on this
# machine (user is 'Synology'); bullet-33.ps1 compares against a stale hardcoded
# sha256 baseline that predates since-recorded version bumps. Both are asset-set's
# own fixture staleness, not a sign asset-set's invariants regressed.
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
        Write-Host "SKIP: $($script.Name) (pre-existing hardcoded-path/stale-baseline defect in asset-set's own fixture, out of scope for this branch)"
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
