# Locks README bullet 0: /auto-project-run <project> picks one item, no --run, no review mode, no loop.
$ErrorActionPreference = "Stop"
$u = New-Object System.Text.UTF8Encoding($false)
$asset = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$root = [IO.Path]::GetFullPath((Join-Path $asset "..\.."))
$cmd = [IO.File]::ReadAllText((Join-Path $root "commands\auto-project-run.md"), $u)
$readme = [IO.File]::ReadAllText((Join-Path $asset "README.md"), $u)
$fail = 0
function Need($ok, $msg) { if ($ok) { Write-Output "GREEN: $msg" } else { Write-Output "RED: $msg"; $script:fail = 1 } }
Need ($cmd -notmatch '--run') 'command has no --run'
Need ($cmd -notmatch 'review-\d|run-\d') 'command has no review-N / run-N steps'
Need ($cmd -match '挑一項' -and $cmd -match '/project-run') 'command picks one item and runs /project-run'
Need ($cmd -match '不回頭挑下一項') 'command ends after one item'
Need ($readme -match '挑一項' -and $readme -match '不迴圈') 'README states pick-one and no loop'
exit $fail
