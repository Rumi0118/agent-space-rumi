param([Parameter(Mandatory=$true)][string]$ProjectRoot,[Parameter(Mandatory=$true)][string]$Script)
$red=@()
$o=& powershell -NoProfile -File $Script -ProjectPath $ProjectRoot 2>&1
if($LASTEXITCODE -ne 0){$red+="consistency script exit $LASTEXITCODE"}
if(($o -join "`n") -match 'MISPLACED'){$red+='MISPLACED rows reported'}
$lines=Get-Content -LiteralPath (Join-Path $ProjectRoot 'STATE.md') -Encoding UTF8
$sc=[array]::FindIndex($lines,[Predicate[string]]{param($l) $l.StartsWith('## 範疇')})
if($sc -lt 0){$red+='scope heading not found'}
elseif(@($lines[($sc+1)..($lines.Count-1)] | Where-Object { $_.TrimStart().StartsWith('|') }).Count -gt 0){$red+='pipe rows remain after the scope heading'}
$h=[array]::FindIndex($lines,[Predicate[string]]{param($l) $l -match '^## 待辦索引表（\d+ 項）\s*$'})
if($h -lt 0){$red+='pending table heading not found'}
else{
  $n=[int]([regex]::Match($lines[$h],'\d+').Value)
  $end=$h+1; while($end -lt $lines.Count -and -not $lines[$end].StartsWith('## ')){$end++}
  $rows=@($lines[($h+1)..($end-1)] | Where-Object { $_.StartsWith('|') }).Count-2
  if($rows -ne $n){$red+="heading says $n, table has $rows data rows"}
}
$st=($lines -join "`n")
if($st -notmatch 'MISPLACED'){$red+='recording section lacks MISPLACED'}
if($red.Count){$red|ForEach-Object{"RED: $_"};exit 1}
'GREEN: project consistency exit 0, no MISPLACED, no rows after the scope heading, heading count matches, recording section updated';exit 0
