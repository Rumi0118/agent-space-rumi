# Locks README bullet 3: the tests lock the command, and tests/self has one test per README goal bullet.
$ErrorActionPreference = "Stop"
$u = New-Object System.Text.UTF8Encoding($false)
$asset = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$root = [IO.Path]::GetFullPath((Join-Path $asset "..\.."))
$cmd = [IO.File]::ReadAllText((Join-Path $root "commands\auto-project-run.md"), $u)
$readme = [IO.File]::ReadAllText((Join-Path $asset "README.md"), $u)
$fail = 0
function Need($ok, $msg) { if ($ok) { Write-Output "GREEN: $msg" } else { Write-Output "RED: $msg"; $script:fail = 1 } }
$bullets = ([regex]::Matches($readme, '(?m)^- .+$')).Count
$tests = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'self-test-*.ps1').Count
Need ($bullets -eq $tests) "tests/self count ($tests) equals README bullet count ($bullets)"
Need (Test-Path (Join-Path $asset 'tests\command_refs_test.py')) 'tests/command_refs_test.py exists'
$ErrorActionPreference = "Continue"; $py = (& python.exe -I (Join-Path $asset 'tests\command_refs_test.py') 2>&1 | Out-String); $ErrorActionPreference = "Stop"
Need ($LASTEXITCODE -eq 0) 'command_refs_test.py passes'
exit $fail
