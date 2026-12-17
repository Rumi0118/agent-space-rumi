param([string[]]$Names)
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
$src = $PSScriptRoot
$out = Split-Path $src -Parent
if (-not $Names) { $Names = Get-ChildItem $src -Filter "0*.html" | ForEach-Object { $_.BaseName } }
Add-Type -AssemblyName System.Drawing
foreach ($n in $Names) {
  $png = Join-Path $out "$n.png"
  if (Test-Path $png) { Remove-Item $png }
  $url = "file:///" + ((Join-Path $src "$n.html") -replace '\\','/')
  Start-Process -FilePath $edge -ArgumentList @("--headless=new","--disable-gpu","--hide-scrollbars","--force-device-scale-factor=1","--window-size=1600,1000","--virtual-time-budget=15000","--screenshot=$png",$url) -Wait -NoNewWindow 2>$null | Out-Null
  if (Test-Path $png) { $i=[System.Drawing.Image]::FromFile($png); "$n.png  $($i.Width)x$($i.Height)  $((Get-Item $png).Length) bytes"; $i.Dispose() } else { "$n.png  FAILED" }
}
