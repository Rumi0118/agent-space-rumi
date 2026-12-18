# O1 audit for plans/pokecard-selfpvp-password-state-flow (rules R1-R4, Q1a/Q1b/Q2/Q3/Q4, D1/D2 per frozen Contract 7c90121)
# ASCII only on purpose (PowerShell 5.1 reads BOM-less files as ANSI). Output dir = $Out.
$ErrorActionPreference = 'Stop'
$Out  = '<LEGACY-BACKUP-REPO>\plans\pokecard-selfpvp-password-state-flow\evidence'
$Nas  = '<NAS-SMB>\OldData\00 Old Game Log\Record\Detail'
$Loc  = '<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail'
$Days = 0..22 | ForEach-Object { ([datetime]'2026-09-30').AddDays($_).ToString('yyyy-MM-dd') }

function Sec($t){ $p=$t.Split(':'); [int]$p[0]*3600+[int]$p[1]*60+[int]$p[2] }

if(Test-Path -LiteralPath "$Out\o1-f-context.txt"){ Remove-Item -LiteralPath "$Out\o1-f-context.txt" }
$daysRows=@(); $att=@(); $nosetup=@(); $setNf=@{}
$prevClass='(none)'
foreach($day in $Days){
  $f = "PokeCard_${day}_Log.txt"
  $np = Join-Path $Nas $f; $lp = Join-Path $Loc $f
  $src=''; $path=''
  if(Test-Path -LiteralPath $np){ $src='NAS'; $path=$np } elseif(Test-Path -LiteralPath $lp){ $src='LOCAL'; $path=$lp }
  if(-not $path){ $daysRows += [pscustomobject]@{Day=$day;Source='MISSING';Lines=0;Setup=0;Check=0;Cutoff='';SetBtnNF=0}; continue }
  $raw = @(Get-Content -LiteralPath $path -Encoding UTF8)
  $cut = ''
  if($day -eq '2026-10-22'){ $m0=[regex]::Match($raw[0],'^(\d\d:\d\d:\d\d)_'); $cut=$m0.Groups[1].Value }  # newest line = first line (log is newest-first)
  $lines = New-Object System.Collections.ArrayList
  foreach($l in $raw){ $m=[regex]::Match($l,'^(\d\d:\d\d:\d\d)_(.*)$'); if($m.Success){ [void]$lines.Add([pscustomobject]@{T=$m.Groups[1].Value;S=(Sec $m.Groups[1].Value);X=$m.Groups[2].Value;Raw=$l}) } }
  $arr = $lines.ToArray(); [array]::Reverse($arr)   # chronological (R1)
  $n=$arr.Count
  $setupIdx=@(); $runIdx=@(); $nf=0; $chk=0
  for($i=0;$i -lt $n;$i++){
    $x=$arr[$i].X
    if($x -eq 'Self_pvp_password setup'){ $setupIdx += $i }
    elseif($x -eq 'run Enter_self_pvp_password'){ $runIdx += $i }
    elseif($x -eq 'Self_pvp_password setup check'){ $chk++ }
    if($x -match 'Not Found: pvp_password_set_btn\.png'){ $nf++ }
  }
  $daysRows += [pscustomobject]@{Day=$day;Source=$src;Lines=$n;Setup=$setupIdx.Count;Check=$chk;Cutoff=$cut;SetBtnNF=$nf}
  # last account marker before an index
  $accAt = { param($idx) for($k=$idx;$k -ge 0;$k--){ if($arr[$k].X -match '^(account\d) enter$'){ return $Matches[1] } }; return 'unknown' }
  for($a=0;$a -lt $setupIdx.Count;$a++){
    $i0=$setupIdx[$a]; $s0=$arr[$i0].S
    $end = if($a+1 -lt $setupIdx.Count){ $setupIdx[$a+1]-1 } else { $n-1 }
    $host_='-';$hostO=$null;$guest='-';$guestO=$null;$ok='-';$okO=$null;$check=$false;$checkO=$null;$failO=$null
    for($j=$i0+1;$j -le $end;$j++){
      $e=$arr[$j]; $off=$e.S-$s0; if($off -lt -3600){ $off+=86400 }
      if($off -gt 120){ break }
      if($e.X -match '^\[pic_click\]\[wait\](?:\[[\d:]+\])? (Found|Failed): pvp_password_(input_host|input_guest|ok_btn)\.png'){
        $res = if($Matches[1] -eq 'Found'){'F'}else{'X'}
        switch($Matches[2]){
          'input_host'  { if($host_  -eq '-'){ $host_=$res;  $hostO=$off } }
          'input_guest' { if($guest  -eq '-'){ $guest=$res;  $guestO=$off } }
          'ok_btn'      { if($ok     -eq '-'){ $ok=$res;     $okO=$off } }
        }
      }
      elseif($e.X -eq 'Self_pvp_password setup check'){ if(-not $check){ $check=$true; $checkO=$off } }
      elseif($e.X -match 'Enter_self_pvp_password fail|BackTitle'){ if($null -eq $failO){ $failO=$off } }
    }
    # R4 classification (fixed order)
    $cls='f'
    if($host_ -eq 'X' -and $guest -eq 'X'){ $cls='a' }
    elseif($host_ -eq 'X' -and $guest -eq 'F'){ $cls='b' }
    elseif($host_ -eq 'F' -and $guest -eq 'X'){ $cls='c' }
    elseif($host_ -eq 'F' -and $guest -eq 'F' -and $ok -eq 'X'){ $cls='d' }
    elseif($host_ -eq 'F' -and $guest -eq 'F' -and $ok -eq 'F' -and -not $check){ $cls='e' }
    elseif($host_ -eq 'F' -and $guest -eq 'F' -and $ok -eq 'F' -and $check){ $cls='ALLOK' }
    # Q1b: dialog first-visible upper bound (min Found offset - 3)
    $fo=@(); if($host_ -eq 'F'){ $fo+=$hostO }; if($guest -eq 'F'){ $fo+=$guestO }
    $q1b = if($fo.Count -gt 0){ ($fo | Measure-Object -Minimum).Minimum - 3 } else { $null }
    $dur = if($check){ $checkO } elseif($null -ne $failO){ $failO } else { $null }
    $att += [pscustomobject]@{Day=$day;Src=$src;T=$arr[$i0].T;Acc=(& $accAt $i0);Host=$host_;HostOff=$hostO;Guest=$guest;GuestOff=$guestO;Ok=$ok;OkOff=$okO;Check=$check;CheckOff=$checkO;FailOff=$failO;DurSec=$dur;Q1b=$q1b;R4=$cls;Success=$check;PrevR4=$prevClass;IdxFile=$i0;Day2=$day}
    $prevClass=$cls
    if($cls -eq 'f'){
      $lo=[Math]::Max(0,$i0-10); $hi=[Math]::Min($n-1,[Math]::Min($i0+10,$end))
      Add-Content -LiteralPath "$Out\o1-f-context.txt" -Encoding UTF8 -Value ("=== $day $($arr[$i0].T) class f (host=$host_ guest=$guest ok=$ok check=$check) ===")
      for($z=$lo;$z -le $hi;$z++){ Add-Content -LiteralPath "$Out\o1-f-context.txt" -Encoding UTF8 -Value $arr[$z].Raw }
    }
  }
  # entries that did not reach setup: each 'run Enter_self_pvp_password' without a setup line before the next run / within 120 s
  for($r=0;$r -lt $runIdx.Count;$r++){
    $ri=$runIdx[$r]; $rs=$arr[$ri].S
    $nextRun = if($r+1 -lt $runIdx.Count){ $runIdx[$r+1] } else { $n }
    $hasSetup=$false; $failO=$null; $nfCount=0
    for($j=$ri+1;$j -lt $nextRun;$j++){
      $off=$arr[$j].S-$rs; if($off -lt -3600){ $off+=86400 }
      if($off -gt 120){ break }
      if($arr[$j].X -eq 'Self_pvp_password setup'){ $hasSetup=$true; break }
      if($arr[$j].X -match 'Not Found: pvp_password_set_btn\.png'){ $nfCount++ }
      if($arr[$j].X -match 'Enter_self_pvp_password fail' -and $null -eq $failO){ $failO=$off }
    }
    if(-not $hasSetup){ $nosetup += [pscustomobject]@{Day=$day;T=$arr[$ri].T;SetBtnNF=$nfCount;FailOffSec=$failO} }
  }
}
$att | Export-Csv -LiteralPath "$Out\o1-attempts.csv" -NoTypeInformation -Encoding UTF8
$daysRows | Export-Csv -LiteralPath "$Out\o1-days.csv" -NoTypeInformation -Encoding UTF8
$nosetup | Export-Csv -LiteralPath "$Out\o1-no-setup.csv" -NoTypeInformation -Encoding UTF8

# ---- summary ----
$N=$att.Count; $M=@($att | ? { $_.Check }).Count
$sb = New-Object System.Text.StringBuilder
function W($s){ [void]$sb.AppendLine($s) }
W "O1 summary (script: o1-audit.ps1; days=$($Days.Count); setup lines(N)=$N; setup check(M, per attempt)=$M)"
W ("days with MISSING log: " + ((@($daysRows | ? { $_.Source -eq 'MISSING' } | % Day)) -join ',') )
W ("sum of per-day Setup lines = " + ($daysRows | Measure-Object Setup -Sum).Sum + " ; sum of per-day 'setup check' lines = " + ($daysRows | Measure-Object Check -Sum).Sum)
W ("10-22 cutoff (newest line time at read) = " + (($daysRows | ? { $_.Day -eq '2026-10-22' }).Cutoff))
W ""
W "R4 x success"
$att | Group-Object R4,Success | Sort-Object Name | % { W ("  {0} : {1}" -f $_.Name,$_.Count) }
W ""
$q1a = @($att | ? { $_.Host -eq 'X' -and $_.Guest -eq 'X' -and $_.Check })
W ("Q1a (host X and guest X but setup check present) = " + $q1a.Count)
$q1a | % { W ("   " + $_.Day + " " + $_.T + " " + $_.Acc) }
$withQ = @($att | ? { $null -ne $_.Q1b })
$mx = if($withQ.Count){ ($withQ | Measure-Object Q1b -Maximum).Maximum } else { 'n/a' }
$mn = if($withQ.Count){ ($withQ | Measure-Object Q1b -Minimum).Minimum } else { 'n/a' }
W ("Q1b: attempts with a Found = {0}; min={1}; max={2}" -f $withQ.Count,$mn,$mx)
W "Q1b distribution (5s buckets):"
$withQ | Group-Object { [int][math]::Floor([double]$_.Q1b/5)*5 } | Sort-Object {[int]$_.Name} | % { W ("   [{0},{1}) : {2}" -f $_.Name,([int]$_.Name+5),$_.Count) }
$q1big = @($withQ | ? { [double]$_.Q1b -ge 17 })
W ("Q1b >= 17s (ALL, success or not) = " + $q1big.Count)
$q1big | % { W ("   {0} {1} {2} host={3}@{4} guest={5}@{6} ok={7} success={8} Q1b={9}" -f $_.Day,$_.T,$_.Acc,$_.Host,$_.HostOff,$_.Guest,$_.GuestOff,$_.Ok,$_.Success,$_.Q1b) }
W ""
W "Q2 host F + guest X, or (host/guest F + ok X):"
$q2 = @($att | ? { ($_.Host -eq 'F' -and $_.Guest -eq 'X') -or ($_.Host -eq 'F' -and $_.Guest -eq 'F' -and $_.Ok -eq 'X') })
W ("   count = " + $q2.Count)
$q2 | % { W ("   {0} {1} {2} R4={3} success={4}" -f $_.Day,$_.T,$_.Acc,$_.R4,$_.Success) }
W ""
$q3 = @($att | ? { -not $_.Check })
W ("Q3 N-M = " + $q3.Count + " ; classes:")
$q3 | Group-Object R4 | % { W ("   R4={0}: {1}" -f $_.Name,$_.Count) }
W ("   unclassified (should be 0 outside f): f count = " + @($q3 | ? { $_.R4 -eq 'f' }).Count)
W ""
W "R4b (host X, guest F) success/fail:"
$att | ? { $_.R4 -eq 'b' } | % { W ("   {0} {1} {2} guest@{3} ok={4} success={5} dur={6}" -f $_.Day,$_.T,$_.Acc,$_.GuestOff,$_.Ok,$_.Success,$_.DurSec) }
W ""
W "F8: failure-path duration (setup -> outer fail/BackTitle) distribution for non-success attempts:"
$fd = @($att | ? { -not $_.Check -and $null -ne $_.DurSec })
W ("   n={0} min={1} max={2} avg={3:N1}" -f $fd.Count,($fd | Measure-Object DurSec -Minimum).Minimum,($fd | Measure-Object DurSec -Maximum).Maximum,($fd | Measure-Object DurSec -Average).Average)
foreach($c in 'a','c','e'){ $g=@($fd | ? { $_.R4 -eq $c }); if($g.Count){ W ("   class {0}: n={1} min={2} max={3}" -f $c,$g.Count,($g | Measure-Object DurSec -Minimum).Minimum,($g | Measure-Object DurSec -Maximum).Maximum) } }
W ("   non-success attempts WITHOUT an outer fail/BackTitle line within 120 s: " + (@($att | ? { -not $_.Check -and $null -eq $_.DurSec } | % { $_.Day + ' ' + $_.T + ' R4=' + $_.R4 }) -join '; '))
$sd = @($att | ? { $_.Check })
W ("   success path (setup -> setup check): n={0} min={1} max={2} avg={3:N1}" -f $sd.Count,($sd | Measure-Object CheckOff -Minimum).Minimum,($sd | Measure-Object CheckOff -Maximum).Maximum,($sd | Measure-Object CheckOff -Average).Average)
W ""
W ("entries that did not reach setup: " + $nosetup.Count + " (run->fail with no setup: " + @($nosetup | ? { $null -ne $_.FailOffSec }).Count + "); set_btn Not Found lines total = " + ($daysRows | Measure-Object SetBtnNF -Sum).Sum)
W ""
W "per-day set_btn NF and setup counts: see o1-days.csv"
W ""
W "Decision (rules frozen in Contract):"
$d1 = ($q1a.Count -ge 1) -or ($q1big.Count -ge 1)
W ("   D1 (Q1a>=1 OR Q1b>=17 attempts>=1) = " + $d1)
W ("   D2 (Q1a=0 AND Q1b max <17)         = " + ((-not $d1)))
$sb.ToString() | Set-Content -LiteralPath "$Out\o1-summary.txt" -Encoding UTF8
$sb.ToString()
