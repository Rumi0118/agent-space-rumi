# Runs every test-*.ps1 in this dir; non-zero exit if any fails.
$fail = 0
foreach ($t in Get-ChildItem "$PSScriptRoot\test-*.ps1" | Sort-Object Name) {
    Write-Output "== $($t.Name)"
    & powershell -NoProfile -ExecutionPolicy Bypass -File $t.FullName
    if ($LASTEXITCODE -ne 0) { $fail++ }
}
if ($fail) { Write-Output "ALL: $fail test file(s) FAILED"; exit 1 }
Write-Output "ALL: PASS"; exit 0
