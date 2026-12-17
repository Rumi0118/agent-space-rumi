param([string]$Repo="C:/Users/User/.claude/agent-space-rumi")
$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $Repo $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
function Has($n){ Test-Path -LiteralPath (Join-Path $Repo $n) }
$p = Join-Path $Repo 'skill/auto-project-run/tests/command_refs_test.py'
$t = ReadF 'skill/auto-project-run/tests/command_refs_test.py'
Need ($t -match 'def test_no_run_flag' -and $t -match 'def test_picks_one_item' -and $t -match 'def test_asset_ships_no_script_or_hook') 'command_refs_test.py has the pick-one tests'
Need ($t -notmatch 'list_runnable|review-2|run-5') 'command_refs_test.py no longer references list_runnable / review-2 / run-5'
$ErrorActionPreference = "Continue"; $out = (& python.exe -I $p 2>&1 | Out-String); $ErrorActionPreference = "Stop"
Write-Output $out
Need ($LASTEXITCODE -eq 0) 'python3 command_refs_test.py exits 0'
exit $fail
