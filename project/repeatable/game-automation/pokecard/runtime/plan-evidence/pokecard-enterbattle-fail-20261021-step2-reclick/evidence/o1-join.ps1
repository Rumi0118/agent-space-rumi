# O1: add screen class (from original-resolution / contact-sheet viewing, recorded below) and BackTitle home verify to o1-table.md -> o1-table-full.md
$rule = 5,10,14,26                 # step-1 FAILs whose EBStuck shows the PVP rule-confirm page
$loadingHome = 7,8,23,31,39        # step-2 FAILs whose home screen still shows loading placeholders
$L='<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-10-21_Log.txt'
function Sec($t){ $p=$t.Split(':'); [int]$p[0]*3600+[int]$p[1]*60+[int]$p[2] }
$main=@(Get-Content $L -Encoding UTF8); [array]::Reverse($main)
$hv=@($main | ? { $_ -match '^(\d\d:\d\d:\d\d)_BackTitle diag: home verify=(\d)' } | % { [pscustomobject]@{T=$Matches[1];S=(Sec $Matches[1]);V=$Matches[2]} })
$rows = Get-Content "$PSScriptRoot\o1-table.md" -Encoding UTF8 | Select-Object -Skip 2
$out=@('| # | FAIL time | step | screen class | EBStuck png | acct | Not Found lines [T-20,T] | next Enter_battle | same acct | sec to next OK | BackTitle home verify (line time) |','|---|---|---|---|---|---|---|---|---|---|---|')
foreach($r in $rows){
  $c=($r -split '\|' | % { $_.Trim() })
  $n=[int]$c[1]; $t=$c[2]; $step=$c[3]; $s=Sec $t
  $cls = if($step -eq '2'){ if($loadingHome -contains $n){'home (loading placeholders)'}else{'home (fully loaded)'} } elseif($step -eq '1'){ if($rule -contains $n){'PVP rule-confirm page'}else{'AI deck list / event detail page'} } else {'other'}
  $m=@($hv | ? { $_.S -ge $s -and $_.S -le $s+90 } | select -First 1)
  $h = if($m){ 'v='+$m[0].V+' ('+$m[0].T+')' } else { 'no diag line (BackTitle early-return)' }
  $out += "| $n | $t | $step | $cls | $($c[5]) | $($c[6]) | $($c[4]) | $($c[9]) | $($c[10]) | $($c[11]) | $h |"
}
$out | Set-Content "$PSScriptRoot\o1-table-full.md" -Encoding UTF8
"rows: $($rows.Count)"
$rows | % { ($_ -split '\|' | % { $_.Trim() })[3] } | group | % { "step $($_.Name) = $($_.Count)" }
$out | Select-Object -Skip 2 | % { ($_ -split '\|')[4].Trim() } | group | % { "$($_.Name) = $($_.Count)" }
