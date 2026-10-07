#requires -Version 5.1
# README bullet coverage (synology-agent-script README #0, #2, #5): the single
# agent CLI entry point advertises memory-* and its full action surface through
# the describe action, which returns a JSON manifest. Read-only: runs describe
# and inspects the manifest. Portable: resolves paths via $PSScriptRoot.
$ErrorActionPreference = 'Stop'

$scriptPath = Join-Path $PSScriptRoot '..\..\script\synology-agent-script.ps1'
$failures = @()

$raw = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -Action describe 2>&1 | Out-String
try {
    $m = $raw | ConvertFrom-Json
} catch {
    Write-Host "[FAIL] 1 issue(s):"
    Write-Host "  - describe output is not valid JSON: $raw"
    exit 1
}

if ($m.name -ne 'synology-agent-script') { $failures += "describe name is not synology-agent-script (got: $($m.name))" }
if ($m.version -notmatch '^v\d+\.\d+\.\d+$') { $failures += "describe version is not vN.N.N (got: $($m.version))" }

$actions = @($m.actions)
$required = @(
    'describe',
    'skills-drift', 'skills-sync-folder', 'skills-add', 'skills-delete', 'skills-init', 'skills-show-config',
    'memory-read', 'memory-write', 'memory-list', 'memory-find', 'memory-update-index',
    'archive-move', 'guarded-replace',
    'git-sync-status', 'git-sync-ff', 'git-sync-test-merge', 'git-sync-upload-ahead'
)
foreach ($a in $required) {
    if ($actions -notcontains $a) { $failures += "describe actions[] is missing: $a" }
}

# Every advertised action must be dispatched by the script's switch.
$src = Get-Content -Raw -LiteralPath $scriptPath
foreach ($a in $actions) {
    if ($a -eq 'describe') { continue }
    if ($src -notmatch ("(?m)^\s*'" + [regex]::Escape($a) + "'\s*\{")) {
        $failures += "advertised action has no dispatch entry: $a"
    }
}

if ($failures.Count -gt 0) {
    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
    foreach ($f in $failures) { Write-Host ("  - " + $f) }
    exit 1
}
Write-Host "[PASS] readme-describe-manifest-actions"
exit 0
