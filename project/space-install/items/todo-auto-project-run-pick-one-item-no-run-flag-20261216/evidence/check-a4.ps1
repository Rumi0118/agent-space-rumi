$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $root="C:/Users/User/.claude/agent-space-rumi/skill/auto-project-run"; $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $root $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
$t = (ReadF 'USER-PROMPT.md') -replace "`r`n","`n"
$q = ([IO.File]::ReadAllText('C:/Users/User/.claude/tmp/apr/quote.txt',$u) -replace "`r`n","`n").Trim()
$i = $t.LastIndexOf('## 2026-12-16')
Need ($i -ge 0) 'USER-PROMPT.md has a 2026-12-16 section'
Need ($i -ge 0 -and $t.Substring($i).Contains($q)) 'the section holds the user quote verbatim'
exit $fail
