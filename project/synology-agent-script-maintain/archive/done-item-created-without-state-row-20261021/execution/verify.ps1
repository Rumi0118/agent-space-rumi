param([Parameter(Mandatory=$true)][string]$SpaceRoot,[Parameter(Mandatory=$true)][string]$FwRoot,[Parameter(Mandatory=$true)][string]$Script)
$red=@()
$proj=Join-Path $SpaceRoot 'project/synology-agent-script-maintain'
& powershell -NoProfile -File $Script -ProjectPath $proj | Out-Null
if($LASTEXITCODE -ne 0){$red+='consistency script exit non-zero'}
$cc=Get-Content -LiteralPath (Join-Path $SpaceRoot 'commands/close-check-rumi.md') -Encoding UTF8
if(-not ($cc | Where-Object { $_ -match '^> 1\. ' -and $_ -match 'FixOrphan' })){$red+='close-check-rumi rule 1 lacks FixOrphan'}
$st=Get-Content -LiteralPath (Join-Path $proj 'STATE.md') -Raw -Encoding UTF8
$sec=(([regex]::Split($st,'(?m)^## ')) | Where-Object { $_ -match 'YYYY-MM-DD' -and $_ -match 'archive/' } | Select-Object -First 1)
if($sec -notmatch 'FixOrphan'){$red+='STATE.md recording section lacks FixOrphan'}
$sk=Get-Content -LiteralPath (Join-Path $FwRoot 'skills/project-run/SKILL.md') -Encoding UTF8
if(-not ($sk | Where-Object { $_ -match '^\*\*Out-of-scope needs' -and $_ -match 'FixOrphan' })){$red+='SKILL section 6 lacks FixOrphan'}
if($red.Count){$red|ForEach-Object{"RED: $_"};exit 1}
'GREEN: all checks pass';exit 0
