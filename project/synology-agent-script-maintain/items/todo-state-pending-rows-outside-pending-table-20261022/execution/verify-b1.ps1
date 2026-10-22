param([Parameter(Mandatory=$true)][string]$FwRoot)
$red=@()
$pr=Join-Path $FwRoot 'skills/project-run'
$t=Join-Path $pr 'tests/self/self-test-check-state-items-consistency-misplaced.ps1'
if(-not (Test-Path -LiteralPath $t)){$red+='new self-test missing'}
else{
  $o=& powershell -NoProfile -File $t 2>&1
  if($LASTEXITCODE -ne 0 -or -not (($o -join "`n") -match 'GREEN')){$red+="new self-test not GREEN: $($o -join ' ')"}
}
$sk=Get-Content -LiteralPath (Join-Path $pr 'SKILL.md') -Encoding UTF8
$s11=@($sk | Where-Object { $_ -match 'MISPLACED' })
if($s11.Count -lt 1){$red+='SKILL.md section 11 lacks MISPLACED'}
if(-not ($sk | Where-Object { $_ -match 'FixOrphan' -and $_ -match 'ERROR' })){$red+='SKILL.md lacks FixOrphan ERROR-on-no-table rule'}
if($red.Count){$red|ForEach-Object{"RED: $_"};exit 1}
'GREEN: new test GREEN; SKILL.md section 11 documents MISPLACED and the no-table ERROR';exit 0
