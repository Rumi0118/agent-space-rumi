# Locks README bullet 3: the tests lock the command.
$ErrorActionPreference = "Stop"
$u = New-Object System.Text.UTF8Encoding($false)
$asset = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$root = [IO.Path]::GetFullPath((Join-Path $asset "..\.."))
$cmd = [IO.File]::ReadAllText((Join-Path $root "commands\auto-project-run.md"), $u)
$readme = [IO.File]::ReadAllText((Join-Path $asset "README.md"), $u)
$fail = 0
function Need($ok, $msg) { if ($ok) { Write-Output "GREEN: $msg" } else { Write-Output "RED: $msg"; $script:fail = 1 } }
Need (Test-Path (Join-Path $asset 'tests\command_refs_test.py')) 'tests/command_refs_test.py exists'
$ErrorActionPreference = "Continue"; $py = (& python.exe -I (Join-Path $asset 'tests\command_refs_test.py') 2>&1 | Out-String); $ErrorActionPreference = "Stop"
Need ($LASTEXITCODE -eq 0) 'command_refs_test.py passes'
exit $fail
