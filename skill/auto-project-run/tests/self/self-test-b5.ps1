# Locks README bullet 1: the asset ships no script and no hook, and no hook is registered.
$ErrorActionPreference = "Stop"
$u = New-Object System.Text.UTF8Encoding($false)
$asset = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$root = [IO.Path]::GetFullPath((Join-Path $asset "..\.."))
$cmd = [IO.File]::ReadAllText((Join-Path $root "commands\auto-project-run.md"), $u)
$readme = [IO.File]::ReadAllText((Join-Path $asset "README.md"), $u)
$fail = 0
function Need($ok, $msg) { if ($ok) { Write-Output "GREEN: $msg" } else { Write-Output "RED: $msg"; $script:fail = 1 } }
Need (-not (Test-Path (Join-Path $asset 'script'))) 'asset has no script/'
Need (-not (Test-Path (Join-Path $asset 'hooks'))) 'asset has no hooks/'
$m = [IO.File]::ReadAllText((Join-Path $root 'install\manifest\hooks-to-ensure.json'), $u)
Need ($m -notmatch 'auto-project-run') 'hooks-to-ensure.json registers no auto-project-run hook'
Need ($readme -match ([regex]::Unescape('\u4e0d\u653e\u8173\u672c\uff0c\u4e5f\u4e0d\u653e hook'))) 'README states no script and no hook'
exit $fail
