# Locks README bullet 2: archive mechanics belong to project-run, not this asset.
$ErrorActionPreference = "Stop"
$u = New-Object System.Text.UTF8Encoding($false)
$asset = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\.."))
$root = [IO.Path]::GetFullPath((Join-Path $asset "..\.."))
$cmd = [IO.File]::ReadAllText((Join-Path $root "commands\auto-project-run.md"), $u)
$readme = [IO.File]::ReadAllText((Join-Path $asset "README.md"), $u)
$fail = 0
function Need($ok, $msg) { if ($ok) { Write-Output "GREEN: $msg" } else { Write-Output "RED: $msg"; $script:fail = 1 } }
$names = Get-ChildItem -LiteralPath $asset -Recurse -File | ForEach-Object { $_.Name }
Need (-not ($names -contains 'archive_item.py') -and -not ($names -contains 'check_archive_prefixes.py')) 'asset holds no archive_item.py or check_archive_prefixes.py'
Need ($readme -match 'archive_item\.py' -and $readme -match 'agent-framework') 'README points the archive mechanics to agent-framework project-run'
Need ($cmd -notmatch 'archive_item\.py') 'command does not call archive_item.py itself'
exit $fail
