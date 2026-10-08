#requires -Version 5.1
# Runs every tests/*.tests.ps1 and tests/self/*.ps1 (except this runner) and reports PASS/FAIL per file.
# Live NAS tests are included; exit 0 only if all of them exit 0. Pure ASCII.
$ErrorActionPreference = 'Continue'
$testsDir = Split-Path -Parent $PSScriptRoot
$self = Split-Path -Leaf $PSCommandPath
$files = @(Get-ChildItem -LiteralPath $testsDir -Filter '*.tests.ps1' -File | Sort-Object Name) +
         @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File | Where-Object { $_.Name -ne $self } | Sort-Object Name)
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
