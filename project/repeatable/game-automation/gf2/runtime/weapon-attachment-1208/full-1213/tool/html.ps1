$ErrorActionPreference = 'Stop'
$sp = 'C:\Users\Rumi_v4\AppData\Local\Temp\claude\s\387411549505\scratchpad'
$out = 'C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\gf2\runtime\weapon-attachment-1208\full-1213'
New-Item -ItemType Directory -Force $out | Out-Null
Add-Type -AssemblyName System.Drawing
$r = Import-Csv "$sp\result.csv" -Encoding UTF8

$codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$ep = New-Object Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality), ([long]80)
function Get-Img($id) {
    $b = New-Object Drawing.Bitmap "$sp\scan\${id}_p.png"
    $s = New-Object Drawing.Bitmap 276, 288
    $g = [Drawing.Graphics]::FromImage($s); $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($b, (New-Object Drawing.Rectangle 0, 0, 276, 288), (New-Object Drawing.Rectangle 0, 0, 460, 480), [Drawing.GraphicsUnit]::Pixel)
    $ms = New-Object IO.MemoryStream; $s.Save($ms, $codec, $ep)
    $g.Dispose(); $s.Dispose(); $b.Dispose()
    [Convert]::ToBase64String($ms.ToArray())
}

function AtkKey($i) { if ($i.atk) { [double]$i.atk } else { -1 } }
function KindKey($i) { @{ '槍口' = 0; '槍身' = 1; '鋒刃' = 2 }[$i.kind] }

$unl = @($r | Where-Object locked -eq 'False')
$lk = @($r | Where-Object locked -eq 'True')
$sections = @(
    @{ key = 'u'; title = '目前沒上鎖（按「批量拆解」會一起拆掉；不勾＝我幫你鎖回去）'; items = $unl; open = $true },
    @{ key = '1'; title = '1. 讀不到或數值異常（保留，需要你看）'; items = @($lk | Where-Object group -eq '1'); open = $true },
    @{ key = '2'; title = '2. 槍口(含前端鋒刃)缺攻擊加成或暴擊傷害 → 解鎖(丟)'; items = @($lk | Where-Object { $_.group -eq '2' }); open = $true },
    @{ key = '3'; title = '3. 槍身(異位打擊)缺攻擊加成 → 解鎖(丟)'; items = @($lk | Where-Object group -eq '3'); open = $true },
    @{ key = '4'; title = '4. 攻擊加成 < 3.4 → 解鎖(丟)'; items = @($lk | Where-Object { $_.group -eq '4' }); open = $true },
    @{ key = '5'; title = '5. 其餘攻擊加成 ≥ 3.4 → 保留'; items = @($lk | Where-Object { $_.group -eq '5' }); open = $false },
    @{ key = '6'; title = '6. 最想要的詞條組合齊全 → 保留'; items = @($lk | Where-Object { $_.group -eq '6' }); open = $false },
    @{ key = '7'; title = '7. 已精調 → 保留'; items = @($lk | Where-Object { $_.group -eq '7' }); open = $false },
    @{ key = '8'; title = '本輪不清：非異位打擊的槍身 → 保留'; items = @($lk | Where-Object group -eq '8'); open = $false }
)

$gname = @{ '1' = '讀值異常'; '2' = '丟：缺詞條'; '3' = '丟：缺攻擊加成'; '4' = '丟：攻加<3.4'; '5' = '留：攻加≥3.4'; '6' = '留：組合齊全'; '7' = '留：已精調'; '8' = '留：本輪不清' }
$sb = New-Object Text.StringBuilder
$sum = New-Object Text.StringBuilder
$total = 0
foreach ($sec in $sections) {
    $items = @($sec.items | Sort-Object @{e = { KindKey $_ } }, @{e = { AtkKey $_ } }, id)
    $total += $items.Count
    $byKind = ($items | Group-Object kind | ForEach-Object { "$($_.Name) $($_.Count)" }) -join '、'
    [void]$sum.AppendLine("<tr><td><a href='#s$($sec.key)' onclick=`"document.getElementById('s$($sec.key)').open=true`">$($sec.title)</a></td><td>$($items.Count)</td><td>$byKind</td></tr>")
    $open = if ($sec.open) { 'open' } else { '' }
    [void]$sb.AppendLine("<details id='s$($sec.key)' $open><summary>$($sec.title)（$($items.Count) 件）</summary><div class='grid'>")
    foreach ($i in $items) {
        $def = if ('2', '3', '4' -contains $i.group) { 1 } else { 0 }
        $chk = if ($def) { 'checked' } else { '' }
        $row = [int]$i.id.Substring(1, 3) + 1; $col = [int]$i.id.Substring(5, 1) + 1
        $atk = if ($i.atk) { "攻加 $($i.atk)" } else { '無攻加' }
        [void]$sb.AppendLine("<label class='c'><img loading='lazy' src='data:image/jpeg;base64,$(Get-Img $i.id)'><span><input type='checkbox' data-id='$($i.id)' data-d='$def' data-l='$($i.locked)' $chk>拆　第${row}列第${col}格</span><span class='m'>$($gname[$i.group])｜$atk</span></label>")
    }
    [void]$sb.AppendLine('</div></details>')
}
if ($total -ne 1634) { throw "total=$total" }

$head = @'
<!doctype html><html lang="zh-Hant"><head><meta charset="utf-8"><title>GF2 配件解鎖清單</title>
<style>
body{font-family:"Microsoft JhengHei",sans-serif;background:#1c1e22;color:#eee;margin:0;padding:0 16px 120px}
a{color:#8cc8ff} table{border-collapse:collapse;margin-bottom:12px} td{border:1px solid #555;padding:4px 10px}
summary{font-size:18px;font-weight:bold;cursor:pointer;padding:10px 0;position:sticky;top:0;background:#1c1e22}
.grid{display:flex;flex-wrap:wrap;gap:8px}
.c{width:276px;background:#2a2d33;border:2px solid #444;border-radius:6px;padding:4px;cursor:pointer}
.c:has(input:checked){border-color:#ff7a30;background:#3a2a20}
.c img{width:276px;height:288px;display:block}
.c span{display:block;font-size:14px} .c .m{color:#aaa;font-size:12px} input{transform:scale(1.4);margin-right:8px}
#bar{position:fixed;left:0;right:0;bottom:0;background:#000;padding:10px 16px;border-top:1px solid #666}
#bar button{font-size:16px;padding:6px 14px;margin-right:12px} #out{width:100%;height:60px;display:none;margin-top:6px}
</style></head><body>
<h2>GF2 武器配件解鎖清單（全部 1634 件）</h2>
<p>勾起來＝要拆（解鎖後批量拆解）。丟的那幾組已經先幫你勾好，只要把想留的取消勾選；想多拆的就勾起來。勾選會自動記住。看完按最下面「複製審核結果」貼回給我。</p>
<table><tr><td>分類（點可跳過去）</td><td>件數</td><td>部位</td></tr>
'@
$tail = @'
<div id="bar"><button onclick="copyResult()">複製審核結果</button><span id="n"></span><textarea id="out" readonly></textarea></div>
<script>
const KEY='gf2-attach-full-1213', cbs=[...document.querySelectorAll('input[type=checkbox]')];
let saved={}; try{saved=JSON.parse(localStorage.getItem(KEY)||'{}')}catch(e){}
cbs.forEach(c=>{if(c.dataset.id in saved)c.checked=!!saved[c.dataset.id]});
function count(){document.getElementById('n').textContent='目前要拆 '+cbs.filter(c=>c.checked).length+' 件'}
document.addEventListener('change',e=>{const c=e.target;if(!c.dataset.id)return;saved[c.dataset.id]=c.checked?1:0;try{localStorage.setItem(KEY,JSON.stringify(saved))}catch(x){}count()});
function copyResult(){
 const n=cbs.filter(c=>c.checked).length;
 const keep=cbs.filter(c=>!c.checked&&c.dataset.d==='1').map(c=>c.dataset.id);
 const add=cbs.filter(c=>c.checked&&c.dataset.d==='0').map(c=>c.dataset.id);
 const t='配件審核結果：要拆 '+n+' 件\n取消勾選(改留) '+keep.length+'：'+(keep.join(',')||'無')+'\n另外勾選(改拆) '+add.length+'：'+(add.join(',')||'無');
 const o=document.getElementById('out');o.value=t;o.style.display='block';o.select();
 if(navigator.clipboard)navigator.clipboard.writeText(t).catch(()=>document.execCommand('copy'));else document.execCommand('copy');
}
count();
</script></body></html>
'@
$html = $head + $sum.ToString() + "<tr><td>合計</td><td>$total</td><td></td></tr></table>`n" + $sb.ToString() + $tail
[IO.File]::WriteAllText("$out\unlock-checklist.html", $html, (New-Object Text.UTF8Encoding $false))
foreach ($sec in $sections) { "$($sec.key)=$(@($sec.items).Count)" }
"size={0:N1}MB" -f ((Get-Item "$out\unlock-checklist.html").Length / 1MB)
Copy-Item "$sp\result.csv" "$out\result.csv"
