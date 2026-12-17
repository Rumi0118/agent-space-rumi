$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $root="C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run"; $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $root $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
$t = ReadF 'README.md'
Need ($t -match 'archive_item\.py' -and $t -match 'agent-framework') 'README keeps the archive-mechanics bullet pointing to agent-framework project-run'
Need ($t -match 'command_refs_test\.py' -and $t -match 'tests/self') 'README names command_refs_test.py and tests/self'
Need ($t -notmatch 'Stop hook|hooks-to-ensure|hook-stop') 'README has no Stop hook or hook registration text'
$n = ([regex]::Matches($t,'(?m)^- .+$')).Count
Need ($n -eq 4) "README has exactly 4 goal bullets (found $n)"
exit $fail
