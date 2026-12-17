# 唯讀：解析 GF2 主 log，輸出每輪 Start->End 總分鐘與各 <Func>_Start 區段分鐘。
# log 為新到舊排列；區段 = 某 *_Start 行到下一個 *_Start（或 GF2_End）的時間差。
param([string[]]$Files, [string]$Out)
$rows=@(); $segs=@()
foreach($f in $Files){
  $date=([regex]::Match($f,'\d{4}-\d{2}-\d{2}')).Value
  $lines=@(Get-Content -Encoding UTF8 $f); [array]::Reverse($lines)
  $run=$null; $cur=$null
  foreach($l in $lines){
    $m=[regex]::Match($l,'^(\d\d):(\d\d):(\d\d)_(.*)$'); if(-not $m.Success){continue}
    $t=[int]$m.Groups[1].Value*3600+[int]$m.Groups[2].Value*60+[int]$m.Groups[3].Value; $txt=$m.Groups[4].Value
    if($txt -like 'GF2_Start*'){ $run=@{start=$t}; $cur=$null; continue }
    if($null -eq $run){continue}
    $ms=[regex]::Match($txt,'^([A-Za-z0-9]+)_Start$')
    if($ms.Success -or $txt -eq 'GF2_End'){
      if($cur){ $d=$t-$cur.t; if($d -lt 0){$d+=86400}; $segs+=[pscustomobject]@{date=$date;run=$run.start;func=$cur.f;min=[math]::Round($d/60,1)} }
      if($txt -eq 'GF2_End'){
        $tot=$t-$run.start; if($tot -lt 0){$tot+=86400}
        $rows+=[pscustomobject]@{date=$date;start=('{0:00}:{1:00}' -f [math]::Floor($run.start/3600),[math]::Floor(($run.start%3600)/60));total_min=[math]::Round($tot/60,1)}
        $run=$null; $cur=$null
      } else { $cur=@{t=$t;f=$ms.Groups[1].Value} }
    }
  }
}
$rows | Format-Table -AutoSize | Out-String | Write-Output
"--- 各區段（跨所有輪）次數／中位數／最大／總和（分鐘）---"
$segs | Group-Object func | ForEach-Object {
  $v=@($_.Group.min | Sort-Object); $med=$v[[int][math]::Floor(($v.Count-1)/2)]
  [pscustomobject]@{func=$_.Name;n=$v.Count;median=$med;max=$v[-1];sum=[math]::Round(($v|Measure-Object -Sum).Sum,1)}
} | Sort-Object sum -Descending | Format-Table -AutoSize | Out-String | Write-Output
if($Out){ $segs | Export-Csv -NoTypeInformation -Encoding UTF8 $Out }
