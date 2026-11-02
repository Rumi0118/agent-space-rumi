#requires -Version 5.1
# Runs every OFFLINE, local-only check and reports PASS/FAIL per file; exit 0 only if all of them exit 0. Pure ASCII.
# Scope: the tests/self/*.ps1 files (except this runner) -- they are static/local checks. The tests/*.tests.ps1 files
# are not run from here: Live ones need the NAS and the rest belong to tests/run-offline.ps1, which owns that suite;
# running them from a self-test would take longer than the runner's per-test limit and write into the asset directory.
$ErrorActionPreference = 'Continue'
$self = Split-Path -Leaf $PSCommandPath
$files = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File | Where-Object { $_.Name -ne $self } | Sort-Object Name)
$bad = @()
# Checks run 4 at a time (each is independent and writes only to its own temp dir); results are printed in file order.
$jobs = @()
foreach ($f in $files) {
    while (@($jobs | Where-Object { $_.State -eq 'Running' }).Count -ge 4) { Start-Sleep -Milliseconds 200 }
    $jobs += Start-Job -ArgumentList $f.FullName -ScriptBlock {
        param($path)
        $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $path 2>&1
        [pscustomobject]@{ Code = $LASTEXITCODE; Tail = @($out | Select-Object -Last 4 | ForEach-Object { "$_" }) }
    }
}
for ($i = 0; $i -lt $files.Count; $i++) {
    $res = Receive-Job -Job $jobs[$i] -Wait -AutoRemoveJob
    if ($res.Code -eq 0) { Write-Host "PASS  $($files[$i].Name)" }
    else { Write-Host "FAIL  $($files[$i].Name) (exit $($res.Code))"; $res.Tail | ForEach-Object { Write-Host "      $_" }; $bad += $files[$i].Name }
}
Write-Host ("{0} file(s), {1} failed" -f $files.Count, $bad.Count)
if ($bad.Count -gt 0) { exit 1 }
exit 0
