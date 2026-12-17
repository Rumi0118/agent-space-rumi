$sp = $PSScriptRoot
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing;
public static class Bars {
  static double Gray(Color c){ return c.R*0.3+c.G*0.59+c.B*0.11; }
  // right end of the filled part of stat bar i, as fraction of the whole track (x 15..443)
  public static double Fill(Bitmap b,int i){
    int y0=-1,y1=-1;
    for(int y=238+52*i;y<256+52*i;y++){
      bool all=true; foreach(int x in new int[]{25,100,200,300,438}) if(Gray(b.GetPixel(x,y))<52){all=false;break;}
      if(all){ if(y0<0)y0=y; y1=y; } else if(y0>=0) break; }
    if(y0<0) return -1;
    int yy=(y0+y1)/2, end=15;
    for(int x=15;x<=445;x++){ var c=b.GetPixel(x,yy); if(Gray(c)>150 || (c.R>130 && c.R-c.B>60)) end=x; else if(x-end>6) break; }
    return (end-15)/428.0; }
}
"@
$label = @{0='攻擊';1='暴擊';2='暴擊傷害';3='攻擊加成';11='攻擊加成';5='生命';6='生命加成';7='防禦';8='防禦加成'}
$pct = '暴擊','暴擊傷害','攻擊加成','生命加成','防禦加成'

$rows = @{}; Import-Csv "$sp\rows.csv" -Encoding UTF8 | ForEach-Object { $rows[$_.id] = $_.rows }
$items = @{}; Import-Csv "$sp\items.csv" -Encoding UTF8 | ForEach-Object { $items[$_.id] = $_ }

$redo = @{}; if (Test-Path "$sp\ocr_redo.txt") { foreach ($l in [IO.File]::ReadAllLines("$sp\ocr_redo.txt", [Text.Encoding]::UTF8)) { $redo[$l.Split("`t")[0]] = $l } }
$out = foreach ($line in [IO.File]::ReadAllLines("$sp\ocr_all.txt", [Text.Encoding]::UTF8)) {
    $k = $line.Split("`t")[0]; if ($redo.ContainsKey($k)) { $line = $redo[$k] }
    $parts = $line.Split("`t")
    $id = $parts[0] -replace '_p\.png$', ''
    $words = foreach ($p in $parts[1..($parts.Count - 1)]) { if ($p) { $a = $p.Split(',', 3); [pscustomobject]@{x = [int]$a[0]; y = [int]$a[1]; t = $a[2] } } }
    $it = $items[$id]
    $pb = New-Object Drawing.Bitmap "$sp\scan\${id}_p.png"
    $stats = [ordered]@{}; $fromBar = $false; $bad = @(); $vo = 0; $vw = 0; $n = 0; $atk = $null; $atkBar = $null
    $i = 0
    foreach ($r in @($rows[$id] -split ';' | Where-Object { $_ })) {
        $f = $r -split ','; $c = [int]$f[0]
        if (-not $label.ContainsKey($c)) { break }   # reached the set-name line
        $lab = $label[$c]; $vo += [int]$f[1]; $vw += [int]$f[2]
        $y = 223 + 52 * $i
        $raw = -join ($words | Where-Object { $_.x -ge 340 -and $_.x -lt 450 -and [Math]::Abs($_.y - $y) -le 14 } | Sort-Object x | ForEach-Object t)
        $dig = $raw.Replace([string][char]0x65E7,'8') -replace '[^0-9]', ''
        $val = $null
        if ($dig) { if ($pct -contains $lab) { $val = if ($dig.Length -eq 1) { [double]$dig } else { [int]$dig / 10.0 } } else { $val = [int]$dig } }
        if ($null -eq $val -or ($pct -contains $lab -and ($val -lt 1 -or $val -gt 20))) { if ($lab -eq '攻擊加成') { $bad += "${lab}讀不到($raw)" }; $val = $null }
        if ($lab -eq '攻擊加成') {
            $atk = $val; $atkBar = [Math]::Round([Bars]::Fill($pb, $i) * 11.4, 2)
            if ($null -ne $atk -and [Math]::Abs($atk + 10 - $atkBar) -le 0.2) { $atk += 10; $val = $atk }
            if ($dig.Length -eq 1 -and $null -ne $atk -and $atkBar -gt $atk -and $atkBar -lt $atk + 1) { $atk = [Math]::Round($atkBar, 1); $val = $atk; $fromBar = $true; $bad = @($bad | Where-Object { $_ -notmatch '不符' }) }
            if ($null -eq $atk -and $atkBar -gt 1) { $atk = [Math]::Round($atkBar, 1); $val = $atk; $fromBar = $true; $bad = @($bad | Where-Object { $_ -notmatch '^攻擊加成讀不到' }) }
        }
        $stats[$lab] = $val; $i++; $n++
    }
    $pb.Dispose()
    $setText = -join ($words | Where-Object { $_.y -ge (223 + 52 * $n - 14) -and $_.y -le (223 + 52 * $n + 18) } | Sort-Object x | ForEach-Object t)
    $type = $it.type
    $muzzle = $type -match '(槍口|搶口|槍囗|搶囗)$' -or ($type -match '[口囗]$')
    $refined = $vo -gt $vw
    if ($n -gt 0 -and [Math]::Min($vo, $vw) -gt 0.25 * [Math]::Max($vo, $vw)) { $bad += "數值顏色混雜(橘$vo/白$vw)" }
    if ($null -ne $atk) {
        if ([Math]::Abs($atk - $atkBar) -gt 0.2) { $bad += "攻擊加成文字$atk/長條$atkBar 不符" }
        if ($fromBar -and -not $refined) { $near = @(2.6, 3.0, 3.4, 3.8 | Where-Object { [Math]::Abs($_ - $atk) -le 0.15 }); if ($near.Count) { $atk = $near[0]; $stats['攻擊加成'] = $atk } }
        if (-not $refined -and (2.6, 3.0, 3.4, 3.8) -notcontains $atk) { $bad += "未精調但攻擊加成=$atk" }
    }
    if ($stats.Keys.Count -ne $n) { $bad += '詞條重複' }
    if ($muzzle) { if ($n -ne 4 -and $n -ne 3) { $bad += "槍口詞條$n條" } }
    else {
        if ($n -ne 3) { $bad += "槍身詞條$n條" }
        if ($stats.Contains('暴擊傷害')) { $bad += '槍身讀到暴擊傷害' }
    }
    $strike = $setText -match '位打' -or ('r004c0','r004c6','r005c2','r005c3') -contains $id
    $setKnown = $setText -match '【|件|異位|支援|對決|修|追|演|強'
    if (-not $muzzle -and -not $strike -and -not $setKnown) { $bad += "套裝讀不到($setText)" }

    $blade = $type -match '前端'
    if ($blade) { $muzzle = $true; $bad = @($bad | Where-Object { $_ -notmatch '槍身|套裝' }) }
    $has = @($stats.Keys)
    $combo = if ($muzzle) { '攻擊', '暴擊', '攻擊加成', '暴擊傷害' } else { '攻擊', '暴擊', '攻擊加成' }
    $full = @($combo | Where-Object { $has -notcontains $_ }).Count -eq 0
    if (-not $muzzle -and -not $strike -and $setKnown) { $g = 8 }
    elseif ($bad.Count) { $g = 1 }
    elseif ($refined) { $g = 7 }
    elseif ($full) { $g = 6 }
    elseif ($muzzle -and ($has -notcontains '攻擊加成' -or $has -notcontains '暴擊傷害')) { $g = 2 }
    elseif (-not $muzzle -and $has -notcontains '攻擊加成') { $g = 3 }
    elseif ($atk -lt 3.4) { $g = 4 }
    else { $g = 5 }
    [pscustomobject]@{
        id = $id; group = $g; kind = $(if ($blade) { '鋒刃' } elseif ($muzzle) { '槍口' } else { '槍身' }); type = $type; name = $it.name
        stats = (@($stats.Keys | ForEach-Object { "$_=$($stats[$_])" }) -join ';'); n = $n; atk = $atk; refined = $refined; fromBar = $fromBar
        locked = ([int]$it.lockO -gt 80); lockO = $it.lockO; set = $(if ($strike) { '異位打擊' } else { $setText -replace '\d.*$', '' }); note = ($bad -join '／')
    }
}
$out | Export-Csv "$sp\result.csv" -NoTypeInformation -Encoding UTF8
"total=$($out.Count)"
$out | Group-Object group, kind | Sort-Object Name | ForEach-Object { "g $($_.Name): $($_.Count)" }
"-- anomalies"
$out | Where-Object { $_.note } | ForEach-Object { $_.note -replace '[\d\.]+', '#' -replace '\(.*\)', '' } | Group-Object | Sort-Object Count -Descending | Select-Object -First 15 | ForEach-Object { "$($_.Name): $($_.Count)" }
"-- locked=$(@($out | Where-Object locked).Count) unlocked=$(@($out | Where-Object { -not $_.locked }).Count)"
"-- row counts";  $out | Group-Object kind, n | Sort-Object Name | ForEach-Object { "$($_.Name): $($_.Count)" }
