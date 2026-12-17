$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $root="C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run"; $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $root $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
$t = ReadF 'SKILL.md'
Need ($t -match '(?m)^version: v0\.10\.0\s*$') 'SKILL.md version is v0.10.0'
Need ($t -notmatch 'list_runnable|Stop hook|RUNNABLE-COUNT|run mode|hook-stop') 'SKILL.md has no list_runnable / Stop hook / run mode text'
exit $fail
