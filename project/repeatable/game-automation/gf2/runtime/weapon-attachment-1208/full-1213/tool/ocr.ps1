param([string]$Dir, [string]$Out, [string]$Filter = '*_p.png', [int]$Scale = 2)
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Media.Ocr.OcrEngine, Windows.Media.Ocr, ContentType = WindowsRuntime]
$null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics, ContentType = WindowsRuntime]
$null = [Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime]
$null = [Windows.Globalization.Language, Windows.Globalization, ContentType = WindowsRuntime]
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Wait-Op($op, $type) { $t = $asTask.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(); $t.Result }
$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromLanguage((New-Object Windows.Globalization.Language 'zh-Hant-TW'))
$sw = New-Object IO.StreamWriter($Out, $false, (New-Object Text.UTF8Encoding $false))
foreach ($f in Get-ChildItem $Dir -Filter $Filter | Sort-Object Name) {
    $src = New-Object Drawing.Bitmap $f.FullName
    $big = New-Object Drawing.Bitmap ($src.Width * $Scale), ($src.Height * $Scale)
    $g = [Drawing.Graphics]::FromImage($big); $g.InterpolationMode = 'HighQualityBicubic'
    $g.DrawImage($src, 0, 0, $big.Width, $big.Height); $g.Dispose(); $src.Dispose()
    $ms = New-Object IO.MemoryStream; $big.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $big.Dispose()
    $ras = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
    $ms.Position = 0
    $w = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForWrite($ras); $ms.CopyTo($w); $w.Flush(); $ms.Dispose()
    $ras.Seek(0)
    $dec = Wait-Op ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($ras)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $sb = Wait-Op ($dec.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $res = Wait-Op ($engine.RecognizeAsync($sb)) ([Windows.Media.Ocr.OcrResult])
    $words = foreach ($l in $res.Lines) { foreach ($wd in $l.Words) { '{0},{1},{2}' -f [int]($wd.BoundingRect.X / $Scale), [int](($wd.BoundingRect.Y + $wd.BoundingRect.Height / 2) / $Scale), $wd.Text } }
    $sw.WriteLine($f.Name + "`t" + ($words -join "`t"))
    $sb.Dispose(); $ras.Dispose()
}
$sw.Close()
