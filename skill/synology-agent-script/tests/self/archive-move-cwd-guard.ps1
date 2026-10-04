#requires -Version 5.1
# Regression check: Test-CwdInsideTargetPath correctly flags when the calling
# process's cwd is inside (or equal to) a target path, and does not false-positive
# when cwd is a sibling directory outside the target tree. Portable: resolves the
# script path via $PSScriptRoot rather than a hardcoded machine path; creates its
# own throwaway temp directories and cleans them up afterward.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
. $scriptPath -Action describe | Out-Null

$failures = @()

function Assert-CwdCheck {
    param([string]$TargetPath, [string]$Cwd, [bool]$Expected, [string]$Label)
    Push-Location -LiteralPath $Cwd
    try {
        $got = Test-CwdInsideTargetPath -TargetPath $TargetPath
    } finally {
        Pop-Location
    }
    if ($got -ne $Expected) {
        $script:failures += "${Label}: expected $Expected, got $got"
    }
}

$suffix = [guid]::NewGuid().ToString('N')
$root = Join-Path $env:TEMP "archive-move-cwd-guard-test-$suffix"
$child = Join-Path $root 'child'
$sibling = Join-Path $env:TEMP "archive-move-cwd-guard-sibling-$suffix"
New-Item -ItemType Directory -Path $child -Force | Out-Null
New-Item -ItemType Directory -Path $sibling -Force | Out-Null

try {
    Assert-CwdCheck -TargetPath $root -Cwd $root -Expected $true -Label 'cwd-equals-target'
    Assert-CwdCheck -TargetPath $root -Cwd $child -Expected $true -Label 'cwd-is-subdirectory-of-target'
    Assert-CwdCheck -TargetPath $root -Cwd $sibling -Expected $false -Label 'cwd-outside-target-tree'
} finally {
    Pop-Location -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $sibling -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] archive-move-cwd-guard"
exit 0
