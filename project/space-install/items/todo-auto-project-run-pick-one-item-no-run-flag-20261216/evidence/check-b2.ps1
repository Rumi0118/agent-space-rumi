param([string]$Repo="C:/Users/User/.claude/agent-space-rumi")
$ErrorActionPreference="Stop"; $u=New-Object System.Text.UTF8Encoding($false); $fail=0
function Need($ok,$msg){ if($ok){Write-Output "GREEN: $msg"}else{Write-Output "RED: $msg"; $script:fail=1} }
function ReadF($n){ $p=Join-Path $Repo $n; if(Test-Path -LiteralPath $p){[IO.File]::ReadAllText($p,$u)}else{""} }
function Has($n){ Test-Path -LiteralPath (Join-Path $Repo $n) }
foreach ($f in 'skill/auto-project-run/script/list_runnable.py','skill/auto-project-run/tests/list_runnable_test.py','skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1','skill/auto-project-run/tests/self/self-test-run-mode-stop-guard.ps1') { Need (-not (Has $f)) "removed: $f" }
foreach ($f in 'self-test-item-scope-ownership.ps1','self-test-no-ask-allow-violation.ps1','self-test-simply-check-in-inventory.ps1','self-test-spec-change-asked-one-by-one.ps1') { Need (-not (Has "skill/auto-project-run/tests/self/$f")) "removed old review self-test: $f" }
$m = ReadF 'install/manifest/hooks-to-ensure.json'
Need ($m.Length -gt 0) 'hooks-to-ensure.json readable'
$ok = $true; try { $null = $m | ConvertFrom-Json } catch { $ok = $false }
Need $ok 'hooks-to-ensure.json is valid JSON'
Need ($m -notmatch 'auto-project-run') 'hooks-to-ensure.json has no auto-project-run hook'
exit $fail
