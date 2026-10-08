# criterion 8: tests/self scripts are pure ASCII (no BOM). hooks/ and script/ are
# checked for the files that must stay ASCII (hooks); script/ files may carry a BOM.
. "$PSScriptRoot\_common.ps1"
$files = @(Get-ChildItem "$script:SkillDir\tests\self\*.ps1") + @(Get-ChildItem "$script:SkillDir\hooks\*.ps1") + @(Get-ChildItem "$script:SkillDir\script\*.ps1")
foreach ($f in $files) {
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    $hi = @($bytes | Where-Object { $_ -gt 127 }).Count
    Assert-True ($hi -eq 0) "$($f.Name): pure ASCII ($hi non-ASCII bytes)"
}
Exit-Result
