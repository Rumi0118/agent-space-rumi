# offline NCC (TM_CCOEFF_NORMED-equivalent, grayscale) multi-scale matcher. No java. Args: -Img -Tpl -Smin -Smax -Step -Out
param([string]$Img,[string]$Tpl,[double]$Smin=1.0,[double]$Smax=1.0,[double]$Step=0.02,[string]$Out)
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @"
using System; using System.Drawing; using System.Drawing.Imaging; using System.Collections.Generic;
public static class Ncc {
  public static float[] Gray(Bitmap b, out int w, out int h){
    w=b.Width; h=b.Height; var r=new float[w*h];
    var d=b.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadOnly,PixelFormat.Format24bppRgb);
    var buf=new byte[d.Stride*h]; System.Runtime.InteropServices.Marshal.Copy(d.Scan0,buf,0,buf.Length); b.UnlockBits(d);
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){ int i=y*d.Stride+x*3; r[y*w+x]=0.114f*buf[i]+0.587f*buf[i+1]+0.299f*buf[i+2]; }
    return r; }
  public static Bitmap Resize(Bitmap src,int w,int h){
    var o=new Bitmap(w,h,PixelFormat.Format24bppRgb);
    using(var g=Graphics.FromImage(o)){ g.InterpolationMode=System.Drawing.Drawing2D.InterpolationMode.HighQualityBicubic; g.PixelOffsetMode=System.Drawing.Drawing2D.PixelOffsetMode.HighQuality; g.DrawImage(src,0,0,w,h);} return o; }
  // full NCC at (px,py)
  static double At(float[] I,int iw,float[] T,int tw,int th,int px,int py,double tm,double tss){
    int n=tw*th; double s=0,ss=0,st=0;
    for(int y=0;y<th;y++){ int io=(py+y)*iw+px, to=y*tw; for(int x=0;x<tw;x++){ double v=I[io+x]; s+=v; ss+=v*v; st+=v*T[to+x]; } }
    double vi=ss-s*s/n; double cov=st-s*tm; double den=Math.Sqrt(Math.Max(vi,1e-9)*tss); if(vi<1e-6) return 0; return cov/den; }
  // returns best (score,x,y) over the image at stride 1 for a (small) pair
  public static double[] Best(float[] I,int iw,int ih,float[] T,int tw,int th,int xmin,int ymin,int xmax,int ymax){
    double tm=0; int n=tw*th; for(int i=0;i<n;i++) tm+=T[i]; tm/=n; double tss=0; for(int i=0;i<n;i++){ double d=T[i]-tm; tss+=d*d; }
    // zero-mean template
    var Tz=new float[n]; for(int i=0;i<n;i++) Tz[i]=(float)(T[i]-tm);
    double best=-2; int bx=0,by=0;
    for(int py=ymin;py<=Math.Min(ymax,ih-th);py++) for(int px=xmin;px<=Math.Min(xmax,iw-tw);px++){
      double sc=At(I,iw,Tz,tw,th,px,py,0.0,tss); if(sc>best){best=sc;bx=px;by=py;} }
    return new double[]{best,bx,by}; }
}
"@ -ReferencedAssemblies System.Drawing
$bi=New-Object System.Drawing.Bitmap $Img; $bt=New-Object System.Drawing.Bitmap $Tpl
$lines=@(); $res=@()
$s=$Smin
while($s -le $Smax+1e-9){
  $tw=[int][Math]::Round($bt.Width*$s); $th=[int][Math]::Round($bt.Height*$s)
  if($tw -ge 6 -and $th -ge 4 -and $tw -lt $bi.Width -and $th -lt $bi.Height){
    $d=[Math]::Max(2,[Math]::Ceiling($tw/60.0)); $d=[int]$d
    # coarse
    $ci=[Ncc]::Resize($bi,[int]($bi.Width/$d),[int]($bi.Height/$d)); $ct=[Ncc]::Resize($bt,[Math]::Max(2,[int]($tw/$d)),[Math]::Max(2,[int]($th/$d)))
    $w1=0;$h1=0;$I1=[Ncc]::Gray($ci,[ref]$w1,[ref]$h1); $w2=0;$h2=0;$T1=[Ncc]::Gray($ct,[ref]$w2,[ref]$h2)
    $r1=[Ncc]::Best($I1,$w1,$h1,$T1,$w2,$h2,0,0,$w1,$h1)
    # refine at full res around coarse best
    $t2=[Ncc]::Resize($bt,$tw,$th); $wi=0;$hi=0;$IF=[Ncc]::Gray($bi,[ref]$wi,[ref]$hi); $wt=0;$ht=0;$TF=[Ncc]::Gray($t2,[ref]$wt,[ref]$ht)
    $cx=[int]($r1[1]*$d); $cy=[int]($r1[2]*$d)
    $r2=[Ncc]::Best($IF,$wi,$hi,$TF,$wt,$ht,[Math]::Max(0,$cx-2*$d),[Math]::Max(0,$cy-2*$d),$cx+2*$d,$cy+2*$d)
    $res += [pscustomobject]@{Scale=[Math]::Round($s,3);TW=$tw;TH=$th;Score=[Math]::Round($r2[0],5);X=[int]$r2[1];Y=[int]$r2[2];Coarse=[Math]::Round($r1[0],4)}
    $ci.Dispose();$ct.Dispose();$t2.Dispose()
  }
  $s+=$Step
}
$res | Sort-Object Score -Descending | Select-Object -First 12 | Format-Table -AutoSize | Out-String | Set-Content $Out -Encoding utf8
"all scales: n=$($res.Count)" | Add-Content $Out -Encoding utf8
$res | Sort-Object Scale | ForEach-Object { "{0:N2} {1}x{2} {3} @({4},{5})" -f $_.Scale,$_.TW,$_.TH,$_.Score,$_.X,$_.Y } | Add-Content $Out -Encoding utf8
Get-Content $Out -TotalCount 16
