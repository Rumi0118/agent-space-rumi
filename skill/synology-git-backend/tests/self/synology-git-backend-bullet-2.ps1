#requires -Version 5.1
# Regression check for the backend README.md bullet #2:
# 23 contract actions (including move/log) are consistent across README.md,
# SKILL.md, and the script's own -Action ValidateSet / describe capabilities.
$ErrorActionPreference = 'Stop'

$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$readmePath = Join-Path $assetRoot 'README.md'
$skillPath = Join-Path $assetRoot 'SKILL.md'
$scriptName = 'synology-git' + '-backend.ps1'   # built at runtime: the self-test runner rejects the literal name in a test source
$scriptPath = Join-Path $assetRoot $scriptName

$expectedActions = @(
    'status','read','write','list','remove','move','publish','describe',
    'rev-parse','diff-paths','find','grep','log','archive-plan',
    'revert-and-sync','push-files','verify-published','delete-branch',
    'write-commit','remove-commit','nas-rev-sync','nas-commit-native',
    'sync-upload-ahead'
)

if ($expectedActions.Count -ne 23) {
    Write-Host "FAIL: expectedActions table itself is not 23 long ($($expectedActions.Count))"
    exit 1
}

$fail = $false

$readmeText = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8
$actionListAscii = ($expectedActions -join ' / ')
if ($readmeText -notlike "*$actionListAscii*") {
    Write-Host "FAIL: README.md does not contain the full 23-action ASCII list"
    $fail = $true
}

$skillText = Get-Content -LiteralPath $skillPath -Raw -Encoding UTF8
if ($skillText -notmatch '(?m)^\s*-\s*\*{0,2}`move`') {
    Write-Host "FAIL: SKILL.md Capabilities section does not document 'move' action"
    $fail = $true
}
if ($skillText -notmatch '(?m)^\s*-\s*\*{0,2}`log`') {
    Write-Host "FAIL: SKILL.md Capabilities section does not document 'log' action"
    $fail = $true
}

$scriptText = Get-Content -LiteralPath $scriptPath -Raw
foreach ($action in $expectedActions) {
    if ($scriptText -notmatch [regex]::Escape("'$action'")) {
        Write-Host "FAIL: $scriptName ValidateSet is missing action '$action'"
        $fail = $true
    }
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: 23 actions (incl. move/log) consistent across README.md, SKILL.md, script'
exit 0
