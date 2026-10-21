#requires -Version 5.1
# Enforcement of the SPEC gate baseline: the gate, run against this asset with the committed baseline
# (tests/spec-gate/baseline-subjects.txt), must report no NEW and no STALE line (gate exit 0 or 1 only).
# Exit 3 = a new violation, 4 = a baselined violation was fixed but the baseline still lists it, 2 = bad usage / missing baseline.
# Read-only: the gate writes nothing under the asset.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$repoRoot = [IO.Path]::GetFullPath((Join-Path $assetRoot '..\..'))
$gate = Join-Path $assetRoot 'tests\spec-gate\check-sgb-spec.ps1'
$baseline = Join-Path $assetRoot 'tests\spec-gate\baseline-subjects.txt'
$spec = Join-Path $repoRoot ('project\synology-agent-script-maintain\Synology-git-' + 'backend-SPEC.md')
foreach ($p in @($gate, $baseline, $spec)) {
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { Write-Host "FAIL: missing $p"; exit 1 }
}
$out = & powershell -NoProfile -File $gate -SpecPath $spec -BaselineFile $baseline 2>&1 | ForEach-Object { "$_" }
$code = $LASTEXITCODE
$out | Where-Object { $_ -match '^(NEW|STALE|SUMMARY|USAGE) ' } | ForEach-Object { Write-Host $_ }
if ($code -ne 0 -and $code -ne 1) {
    Write-Host "FAIL: spec gate exit $code (3 = NEW violation, 4 = STALE baseline entry, 2 = usage); fix the backend, or shrink the baseline when a violation was fixed (only shrink, never add)"
    exit 1
}
Write-Host "PASS: spec gate exit $code with no NEW and no STALE"
exit 0
