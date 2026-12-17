$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $root="C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run"; $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $root $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
$t = ReadF 'README.md'
Need ($t -match '/auto-project-run <') 'README names /auto-project-run <project> usage'
Need ($t -match '挑一項') 'README says it picks one item'
Need ($t -match '/project-run') 'README says the item runs through /project-run'
Need ($t -match '不迴圈') 'README says it ends without looping'
Need ($t -match '2026-12-16') 'README cites the 2026-12-16 user ruling'
Need ($t -notmatch 'list_runnable|RUNNABLE') 'README does not mention list_runnable or RUNNABLE'
exit $fail
