$sp = $PSScriptRoot
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Collections.Generic; using System.Text;
public static class Rows {
  public static List<double[]> Reps = new List<double[]>();
  public static List<string> RepSrc = new List<string>();
  static double Gray(Color c){ return (c.R*0.3+c.G*0.59+c.B*0.11); }
  static bool Bar(Bitmap b,int i){
    for(int y=238+52*i;y<256+52*i;y++){
      bool all=true; foreach(int x in new int[]{25,100,200,300,438}) if(Gray(b.GetPixel(x,y))<52){all=false;break;}
      if(all) return true; }
    return false; }
  static int Cluster(Bitmap b,int i,string src){
    int y0=223+52*i-13; var v=new double[100*26]; double mn=999,mx=0; int k=0;
    for(int y=y0;y<y0+26;y++) for(int x=12;x<112;x++){ double g=Gray(b.GetPixel(x,y)); v[k++]=g; if(g<mn)mn=g; if(g>mx)mx=g; }
    for(k=0;k<v.Length;k++) v[k]=(v[k]-mn)/Math.Max(1,mx-mn);
    int best=-1; double bd=9;
    for(int r=0;r<Reps.Count;r++){ double s=0; for(k=0;k<v.Length;k++) s+=Math.Abs(v[k]-Reps[r][k]); s/=v.Length; if(s<bd){bd=s;best=r;} }
    if(bd<0.045) return best;
    Reps.Add(v); RepSrc.Add(src+":"+i); return Reps.Count-1; }
  public static string Scan(string path,string id){
    using(var b=new Bitmap(path)){
      var sb=new StringBuilder();
      for(int i=0;i<5;i++){
        if(!Bar(b,i)) break;
        int o=0,w=0; for(int y=223+52*i-12;y<223+52*i+12;y++) for(int x=370;x<448;x++){ var c=b.GetPixel(x,y);
          if(c.R>140&&c.G>45&&c.G<160&&c.B<100&&c.R-c.B>80) o++; else if(c.R>160&&c.G>160&&c.B>160) w++; }
        if(sb.Length>0) sb.Append(';');
        sb.Append(Cluster(b,i,id)+","+o+","+w);
      }
      return sb.ToString(); } }
}
"@
$out = foreach ($f in Get-ChildItem "$sp\scan" -Filter *_p.png | Sort-Object Name) {
    $id = $f.BaseName -replace '_p$', ''
    [pscustomobject]@{id = $id; rows = [Rows]::Scan($f.FullName, $id) }
}
$out | Export-Csv "$sp\rows.csv" -NoTypeInformation -Encoding UTF8
"panels=$($out.Count) clusters=$([Rows]::Reps.Count)"
$out | ForEach-Object { @($_.rows -split ';' | Where-Object { $_ }).Count } | Group-Object | Sort-Object Name | ForEach-Object { "rows $($_.Name): $($_.Count)" }

# one sample crop per label cluster, with its use count
$use = @{}; foreach ($o in $out) { foreach ($r in $o.rows -split ';') { if ($r) { $use[[int]($r -split ',')[0]]++ } } }
$n = [Rows]::Reps.Count
$m = New-Object Drawing.Bitmap 800, ([Math]::Max(1, [Math]::Ceiling($n / 4.0)) * 34)
$g = [Drawing.Graphics]::FromImage($m); $g.Clear([Drawing.Color]::Gray)
$font = New-Object Drawing.Font 'Consolas', 10
for ($c = 0; $c -lt $n; $c++) {
    $src = [Rows]::RepSrc[$c] -split ':'
    $b = New-Object Drawing.Bitmap "$sp\scan\$($src[0])_p.png"
    $x = ($c % 4) * 200; $y = [Math]::Floor($c / 4) * 34
    $g.DrawString("$c x$($use[$c])", $font, [Drawing.Brushes]::Yellow, $x + 2, $y + 8)
    $g.DrawImage($b, (New-Object Drawing.Rectangle ($x + 80), ($y + 4), 100, 26), (New-Object Drawing.Rectangle 12, (210 + 52 * [int]$src[1]), 100, 26), [Drawing.GraphicsUnit]::Pixel)
    $b.Dispose()
}
$g.Dispose(); $m.Save("$sp\clusters.png"); $m.Dispose()
