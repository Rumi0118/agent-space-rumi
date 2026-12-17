param([string]$Repo="C:/Users/User/.claude/agent-space-rumi")
$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $Repo $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
function Has($n){ Test-Path -LiteralPath (Join-Path $Repo $n) }
$t = ReadF 'commands/auto-project-run.md'
Need ($t.Length -gt 0) 'command file exists'
Need ($t -notmatch '--run') 'command file has no --run'
Need ($t -notmatch 'review-[0-9]|run-[0-9]|review 模式|run 模式') 'command file has no review/run mode steps'
Need ($t -match 'todo-' -and $t -match 'contract-' -and $t -match 'plan-' -and $t -match 'execute-' -and $t -match 'qa-') 'command file lists the five candidate prefixes'
Need ($t -match '挑一項' -and $t -match '/project-run') 'command file picks one item and runs /project-run'
Need ($t -match '不回頭挑下一項' -or $t -match '不接著做下一項') 'command file ends after one item (no loop)'
Need ($t -notmatch '執行指示') 'command file requires no 執行指示'
Need ($t -notmatch '(使用|用|打|呼叫) ?AskUserQuestion') 'command file adds no AskUserQuestion of its own'
exit $fail
