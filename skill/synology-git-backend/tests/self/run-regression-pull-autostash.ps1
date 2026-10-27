#requires -Version 5.1
# Runs every OFFLINE, local-only check and reports PASS/FAIL per file; exit 0 only if all of them exit 0. Pure ASCII.
# Scope: the tests/self/*.ps1 files (except this runner) -- they are static/local checks. The tests/*.tests.ps1 files
# are not run from here: Live ones need the NAS and the rest belong to tests/run-offline.ps1, which owns that suite;
# running them from a self-test would take longer than the runner's per-test limit and write into the asset directory.
$ErrorActionPreference = 'Continue'
$self = Split-Path -Leaf $PSCommandPath
$files = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File | Where-Object { $_.Name -ne $self } | Sort-Object Name)
$bad = @()
foreach ($f in $files) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $f.FullName 2>&1
    $code = $LASTEXITCODE
    if ($code -eq 0) { Write-Host "PASS  $($f.Name)" }
    else { Write-Host "FAIL  $($f.Name) (exit $code)"; ($out | Select-Object -Last 4) | ForEach-Object { Write-Host "      $_" }; $bad += $f.Name }
}
Write-Host ("{0} file(s), {1} failed" -f $files.Count, $bad.Count)
if ($bad.Count -gt 0) { exit 1 }
exit 0
