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
Need ($cmd -match ([regex]::Unescape('\u6311\u4e00\u9805')) -and $cmd -match '/project-run') 'command picks one item and runs /project-run'
Need ($cmd -match ([regex]::Unescape('\u4e0d\u56de\u982d\u6311\u4e0b\u4e00\u9805'))) 'command ends after one item'
Need ($readme -match ([regex]::Unescape('\u6311\u4e00\u9805')) -and $readme -match ([regex]::Unescape('\u4e0d\u8ff4\u5708'))) 'README states pick-one and no loop'
exit $fail
