# O1 enumeration: rules R1-R4 per Contract. Output: o1-table.md
$L='<DROPBOX-ROOT>\Game\Ankulua\0AutoLog'
$D="$L\Detail"
function Sec($t){ $p=$t.Split(':'); [int]$p[0]*3600+[int]$p[1]*60+[int]$p[2] }
function Parse($line){ if($line -match '^(\d\d:\d\d:\d\d)_(.*)$'){ [pscustomobject]@{T=$Matches[1];S=(Sec $Matches[1]);X=$Matches[2]} } }
$main = @(Get-Content "$L\PokeCard_2026-10-21_Log.txt" -Encoding UTF8 | % { Parse $_ } | ? { $_ }); [array]::Reverse($main)
$det  = @(Get-Content "$D\PokeCard_2026-10-21_Log.txt" -Encoding UTF8 | % { Parse $_ } | ? { $_ }); [array]::Reverse($det)
$tpl=@{'1778119210457.png'='1';'pvp_s1_ready_wanfa.png'='2';'pvp_others_battle_btn.png'='3'}
$acc=''; $ev=@()
foreach($m in $main){
  if($m.X -match '^(account\d) enter$'){ $acc=$Matches[1] }
  if($m.X -match 'Enter_battle (OK|FAIL)'){ $ev += [pscustomobject]@{T=$m.T;S=$m.S;R=$Matches[1];Acc=$acc} }
}
$nf=@($det | ? { $_.X -match 'Not Found: (?:P\()?(1778119210457\.png|pvp_s1_ready_wanfa\.png|pvp_others_battle_btn\.png)' } | % { $_ | Add-Member -PassThru -MemberType NoteProperty -Name Tpl -Value $tpl[$Matches[1]] })
$eb=@(Get-ChildItem $D -File | ? { $_.Name -like '*EBStuck*' -and $_.LastWriteTime.Date -eq [datetime]'2026-10-21' } | sort Name | % { [pscustomobject]@{N=$_.Name;S=(Sec ($_.Name.Substring(0,2)+':'+$_.Name.Substring(2,2)+':'+$_.Name.Substring(4,2)));Used=$false;Acc=($_.Name -replace '^\d{6}_(account\d)EBStuck.*','$1')} })
$rows=@(); $i=0
for($k=0;$k -lt $ev.Count;$k++){
  $e=$ev[$k]; if($e.R -ne 'FAIL'){continue}
  $i++
  $w=@($nf | ? { $_.S -ge $e.S-20 -and $_.S -le $e.S })
  $kinds=@($w | % Tpl | sort -Unique)
  $step = if($kinds.Count -eq 1){ $kinds[0] } else { 'unk' }
  $pair=@($eb | ? { -not $_.Used -and $_.S -ge $e.S-5 -and $_.S -le $e.S })
  $png=''; $pacc=''
  if($pair.Count -ge 1){ $p=$pair[-1]; $p.Used=$true; $png=$p.N; $pacc=$p.Acc }
  $nx=$null; for($j=$k+1;$j -lt $ev.Count;$j++){ $nx=$ev[$j]; break }
  $nxOK=$null; for($j=$k+1;$j -lt $ev.Count;$j++){ if($ev[$j].R -eq 'OK'){ $nxOK=$ev[$j]; break } }
  $same = if($nx){ if($nx.Acc -eq $e.Acc){'same'}else{'diff'} } else {'n/a'}
  $rows += [pscustomobject]@{N=$i;T=$e.T;Step=$step;NfLines=(($w | % { $_.T+'/'+$_.Tpl }) -join ',');Png=$png;Acc=$e.Acc;PngAcc=$pacc;AccOK=($e.Acc -eq $pacc);Next=($(if($nx){$nx.T+' '+$nx.R+' '+$nx.Acc}else{'none'}));Same=$same;SecToOK=($(if($nxOK){$nxOK.S-$e.S}else{'none'}))}
}
$out=@('| # | FAIL time (main log) | step | Not Found lines in [T-20,T] | EBStuck png | acct(main enter) | acct(png) | match | next Enter_battle | same acct? | sec to next OK |','|---|---|---|---|---|---|---|---|---|---|---|')
foreach($r in $rows){ $out += "| $($r.N) | $($r.T) | $($r.Step) | $($r.NfLines) | $($r.Png) | $($r.Acc) | $($r.PngAcc) | $($r.AccOK) | $($r.Next) | $($r.Same) | $($r.SecToOK) |" }
$out | Set-Content "$PSScriptRoot\o1-table.md" -Encoding UTF8
"FAIL=$($rows.Count) OKcount=$(@($ev | ? R -eq 'OK').Count) detailNotFoundFailLines=$((@($det | ? { $_.X -match 'Enter_battle FAIL' })).Count)"
"steps: " + (($rows | group Step | % { $_.Name+'='+$_.Count }) -join ' ')
"unpaired FAIL: " + @($rows | ? { -not $_.Png }).Count + "  unpaired png: " + @($eb | ? { -not $_.Used }).Count + " ebTotal=" + $eb.Count
"acct mismatch: " + @($rows | ? { -not $_.AccOK }).Count
"same acct next: " + (($rows | group Same | % { $_.Name+'='+$_.Count }) -join ' ')
