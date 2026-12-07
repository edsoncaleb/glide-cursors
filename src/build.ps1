<#
  Glide cursors - generador.
  Dibuja todos los cursores y exporta:
    windows/cursors/*.cur|*.ani   (Windows)
    linux/theme/cursors/*         (tema Xcursor para Linux)
    macos/png/*.png + hotspots.json
    assets/preview.png
  Uso (Windows PowerShell 5.1 o PowerShell 7 en Windows):
    powershell -ExecutionPolicy Bypass -File src\build.ps1 -ArtScale 0.75
  ArtScale: tamano del dibujo dentro del lienzo (1.0 = grande, 0.75 = por defecto).
#>
param([double]$ArtScale = 0.75)

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$winDir = Join-Path $root 'windows\cursors'
$linDir = Join-Path $root 'linux\theme\cursors'
$pngDir = Join-Path $root 'macos\png'
$astDir = Join-Path $root 'assets'
foreach($d in $winDir,$linDir,$pngDir,$astDir){ New-Item -ItemType Directory -Force $d | Out-Null }
Get-ChildItem $winDir,$linDir,$pngDir -File -ErrorAction SilentlyContinue | Remove-Item -Force

$ss = 8
$art = $ArtScale
$sizes = 24,32,48,64          # Linux usa todos; Windows usa 32, 48 y 64
$GP = 'System.Drawing.Drawing2D.GraphicsPath'
$dark = [System.Drawing.ColorTranslator]::FromHtml('#333333')

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class XC {
  public static byte[] Pixels(Bitmap b){
    Rectangle r = new Rectangle(0,0,b.Width,b.Height);
    BitmapData d = b.LockBits(r, ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    byte[] buf = new byte[d.Stride*b.Height];
    Marshal.Copy(d.Scan0, buf, 0, buf.Length);
    b.UnlockBits(d);
    byte[] o = new byte[b.Width*b.Height*4];
    for(int y=0;y<b.Height;y++) for(int x=0;x<b.Width;x++){
      int i=y*d.Stride+x*4, j=(y*b.Width+x)*4; int a=buf[i+3];
      o[j]=(byte)(buf[i]*a/255); o[j+1]=(byte)(buf[i+1]*a/255); o[j+2]=(byte)(buf[i+2]*a/255); o[j+3]=(byte)a;
    }
    return o;
  }
}
'@

# ---------- geometria ----------
function PF($x,$y){ New-Object System.Drawing.PointF ([single]$x),([single]$y) }
function Poly($pts){
  $p = New-Object $GP
  $l = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
  foreach($q in $pts){ $l.Add((PF $q[0] $q[1])) }
  $p.AddPolygon($l.ToArray()); $p
}
function Seg($x1,$y1,$x2,$y2){ $p = New-Object $GP; $p.AddLine([single]$x1,[single]$y1,[single]$x2,[single]$y2); $p }
function Arc($cx,$cy,$r,$a,$sw){
  $p = New-Object $GP
  $p.AddArc([single]($cx-$r),[single]($cy-$r),[single](2*$r),[single](2*$r),[single]$a,[single]$sw); $p
}
function Ell($cx,$cy,$r){
  $p = New-Object $GP
  $p.AddEllipse([single]($cx-$r),[single]($cy-$r),[single](2*$r),[single](2*$r)); $p
}
function RRect($x,$y,$w,$h,$r){
  $p = New-Object $GP; $d = [single](2*$r)
  $p.AddArc([single]$x,[single]$y,$d,$d,180,90)
  $p.AddArc([single]($x+$w-$d),[single]$y,$d,$d,270,90)
  $p.AddArc([single]($x+$w-$d),[single]($y+$h-$d),$d,$d,0,90)
  $p.AddArc([single]$x,[single]($y+$h-$d),$d,$d,90,90)
  $p.CloseFigure(); $p
}
function Txt($s,$x,$y,$sz){
  $p = New-Object $GP
  $ff = New-Object System.Drawing.FontFamily 'Segoe UI'
  $p.AddString($s,$ff,1,[single]$sz,(PF $x $y),[System.Drawing.StringFormat]::GenericDefault); $p
}
function Xf($path,$dx,$dy,$sc,$rot,$cx,$cy){
  $c = $path.Clone()
  $m = New-Object System.Drawing.Drawing2D.Matrix
  if($rot -ne 0){ $m.RotateAt([single]$rot,(PF $cx $cy)) }
  $m.Scale([single]$sc,[single]$sc,[System.Drawing.Drawing2D.MatrixOrder]::Append)
  $m.Translate([single]$dx,[single]$dy,[System.Drawing.Drawing2D.MatrixOrder]::Append)
  $c.Transform($m); $c
}
$arrowPts = @(@(0,0),@(18,10.2),@(8.7,12.9),@(8.2,13.3),@(4.1,20.2))
function Arrow($dx,$dy,$sc){ Xf (Poly $arrowPts) $dx $dy $sc 0 0 0 }
function It($p,$k,$w=1.6,$o=3.2){ @{p=$p;k=$k;w=$w;o=$o} }

# ---------- render ----------
function MkPen($col,$w){
  $pn = New-Object System.Drawing.Pen $col,([single]$w)
  $pn.LineJoin='Round'; $pn.StartCap='Round'; $pn.EndCap='Round'; $pn
}
function Render($items,$hx,$hy,$sz){
  $S = $sz*$ss; $u = $S/32.0; $ue = $u*$art
  $bmp = New-Object System.Drawing.Bitmap $S,$S,([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent)
  $ao = [System.Drawing.Drawing2D.MatrixOrder]::Append
  $sm = New-Object System.Drawing.Drawing2D.Matrix
  $sm.Translate([single](-$hx),[single](-$hy),$ao)
  $sm.Scale([single]$art,[single]$art,$ao)
  $sm.Translate([single]$hx,[single]$hy,$ao)
  $sm.Scale([single]$u,[single]$u,$ao)
  $sh = New-Object System.Drawing.Drawing2D.Matrix; $sh.Translate([single](0.6*$u),[single](1.4*$u))
  $sc = @()
  foreach($it in $items){
    $c = $it.p.Clone(); $c.Transform($sm)
    $s2 = $c.Clone(); $s2.Transform($sh)
    $ow = if($it.k -eq 'fill'){ $it.o } else { $it.w + 2.6 }
    $sc += ,@{c=$c;s=$s2;k=$it.k;w=$it.w;ow=$ow}
  }
  foreach($x in $sc){
    for($i=6;$i -ge 1;$i--){
      $pn = MkPen ([System.Drawing.Color]::FromArgb((10-$i),0,0,0)) (($x.ow+$i*1.2)*$ue)
      $g.DrawPath($pn,$x.s)
    }
  }
  foreach($x in $sc){ $g.DrawPath((MkPen ([System.Drawing.Color]::White) ($x.ow*$ue)),$x.c) }
  $br = New-Object System.Drawing.SolidBrush $dark
  foreach($x in $sc){
    if($x.k -eq 'fill'){ $g.FillPath($br,$x.c); $g.DrawPath((MkPen $dark (0.8*$ue)),$x.c) }
    else { $g.DrawPath((MkPen $dark ($x.w*$ue)),$x.c) }
  }
  $g.Dispose()
  $out = New-Object System.Drawing.Bitmap $sz,$sz,([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g2 = [System.Drawing.Graphics]::FromImage($out)
  $g2.InterpolationMode='HighQualityBicubic'; $g2.PixelOffsetMode='HighQuality'; $g2.CompositingQuality='HighQuality'
  $g2.DrawImage($bmp,0,0,$sz,$sz); $g2.Dispose(); $bmp.Dispose()
  $out
}

# ---------- formatos ----------
# Windows .cur con varios tamanos (PNG incrustado)
function Get-CurBytes($bmps,$hxs,$hys){
  $pngs = @()
  foreach($b in $bmps){ $ms = New-Object System.IO.MemoryStream; $b.Save($ms,[System.Drawing.Imaging.ImageFormat]::Png); $pngs += ,($ms.ToArray()) }
  $o = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $o
  $bw.Write([uint16]0); $bw.Write([uint16]2); $bw.Write([uint16]$pngs.Count)
  $off = 6 + 16*$pngs.Count
  for($i=0;$i -lt $pngs.Count;$i++){
    $w = $bmps[$i].Width
    $bw.Write([byte]$w); $bw.Write([byte]$w); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([uint16]$hxs[$i]); $bw.Write([uint16]$hys[$i])
    $bw.Write([uint32]$pngs[$i].Length); $bw.Write([uint32]$off)
    $off += $pngs[$i].Length
  }
  foreach($p in $pngs){ $bw.Write($p) }
  $bw.Flush(); ,$o.ToArray()
}
# Windows .ani (cursor animado)
function Save-Ani($frames,$file,$rate){
  $body = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $body
  $a = [System.Text.Encoding]::ASCII
  $bw.Write($a.GetBytes('ACON'))
  $bw.Write($a.GetBytes('anih')); $bw.Write([uint32]36)
  $bw.Write([uint32]36); $bw.Write([uint32]$frames.Count); $bw.Write([uint32]$frames.Count)
  $bw.Write([uint32]0); $bw.Write([uint32]0); $bw.Write([uint32]0); $bw.Write([uint32]0)
  $bw.Write([uint32]$rate); $bw.Write([uint32]1)
  $listLen = 4
  foreach($f in $frames){ $listLen += 8 + $f.Length + ($f.Length % 2) }
  $bw.Write($a.GetBytes('LIST')); $bw.Write([uint32]$listLen); $bw.Write($a.GetBytes('fram'))
  foreach($f in $frames){
    $bw.Write($a.GetBytes('icon')); $bw.Write([uint32]$f.Length); $bw.Write($f)
    if($f.Length % 2){ $bw.Write([byte]0) }
  }
  $bw.Flush(); $bytes = $body.ToArray()
  $fs = [System.IO.File]::Create($file); $w2 = New-Object System.IO.BinaryWriter $fs
  $w2.Write($a.GetBytes('RIFF')); $w2.Write([uint32]$bytes.Length); $w2.Write($bytes)
  $w2.Close(); $fs.Close()
}
# Linux Xcursor (varios tamanos, animado si hay varios cuadros)
$XT = [uint32]4294770690   # 0xFFFD0002
function Save-XCursor($frames,$hxs,$hys,$delay,$file){
  $chunks = @()
  for($si=0;$si -lt $sizes.Count;$si++){
    for($fi=0;$fi -lt $frames.Count;$fi++){
      $b = $frames[$fi][$si]
      $chunks += ,@{s=$sizes[$si];w=$b.Width;h=$b.Height;hx=$hxs[$si];hy=$hys[$si];px=[XC]::Pixels($b)}
    }
  }
  $ms = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $ms
  $bw.Write([uint32]1920295768); $bw.Write([uint32]16); $bw.Write([uint32]65536); $bw.Write([uint32]$chunks.Count)  # "Xcur", 16, 0x10000
  $off = 16 + 12*$chunks.Count
  foreach($c in $chunks){ $bw.Write($XT); $bw.Write([uint32]$c.s); $bw.Write([uint32]$off); $off += 36 + $c.px.Length }
  foreach($c in $chunks){
    $bw.Write([uint32]36); $bw.Write($XT); $bw.Write([uint32]$c.s); $bw.Write([uint32]1)
    $bw.Write([uint32]$c.w); $bw.Write([uint32]$c.h); $bw.Write([uint32]$c.hx); $bw.Write([uint32]$c.hy); $bw.Write([uint32]$delay)
    $bw.Write($c.px)
  }
  $bw.Flush(); [System.IO.File]::WriteAllBytes($file,$ms.ToArray())
}

# ---------- definiciones (rejilla de 32x32; hx/hy = punto activo) ----------
# lx = nombre del cursor en Linux
$dbl = @(@(16,3),@(22,10),@(18,10),@(18,22),@(22,22),@(16,29),@(10,22),@(14,22),@(14,10),@(10,10))
$defs = [ordered]@{}
$defs['Arrow']       = @{lx='left_ptr';hx=4;hy=3;anim=$false;f={param($i) ,@((It (Arrow 4 3 1) 'fill'))}}
$defs['Help']        = @{lx='question_arrow';hx=3;hy=2;anim=$false;f={param($i) ,@((It (Arrow 3 2 0.8) 'fill'),(It (Txt '?' 16.5 12.5 16) 'fill' 0 2.4))}}
$defs['AppStarting'] = @{lx='left_ptr_watch';hx=3;hy=2;anim=$true;f={param($i) ,@((It (Arrow 3 2 0.8) 'fill'),(It (Arc 22.5 22.5 5.2 ($i*30) 270) 'line' 2.4))}}
$defs['Wait']        = @{lx='watch';hx=16;hy=16;anim=$true;f={param($i) ,@((It (Arc 16 16 10 ($i*30) 270) 'line' 3.4))}}
$defs['Crosshair']   = @{lx='crosshair';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Seg 16 4 16 12) 'line' 1.8),(It (Seg 16 20 16 28) 'line' 1.8),(It (Seg 4 16 12 16) 'line' 1.8),(It (Seg 20 16 28 16) 'line' 1.8))}}
$defs['IBeam']       = @{lx='xterm';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Seg 16 6 16 26) 'line' 1.8),(It (Seg 11.5 6 20.5 6) 'line' 1.8),(It (Seg 11.5 26 20.5 26) 'line' 1.8))}}
$defs['NWPen']       = @{lx='pencil';hx=5;hy=27;anim=$false;f={param($i) ,@((It (Xf (Poly @(@(0,0),@(-2.4,-5),@(-2.4,-20),@(2.4,-20),@(2.4,-5))) 5 27 1 45 0 0) 'fill'))}}
$defs['No']          = @{lx='crossed_circle';hx=3;hy=2;anim=$false;f={param($i) ,@((It (Arrow 3 2 0.8) 'fill'),(It (Ell 22.5 22.5 6) 'line' 2.2),(It (Seg 18.3 18.3 26.7 26.7) 'line' 2.2))}}
$defs['SizeNS']      = @{lx='sb_v_double_arrow';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Xf (Poly $dbl) 0 0 1 0 16 16) 'fill'))}}
$defs['SizeWE']      = @{lx='sb_h_double_arrow';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Xf (Poly $dbl) 0 0 1 90 16 16) 'fill'))}}
$defs['SizeNWSE']    = @{lx='bottom_right_corner';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Xf (Poly $dbl) 0 0 1 -45 16 16) 'fill'))}}
$defs['SizeNESW']    = @{lx='bottom_left_corner';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Xf (Poly $dbl) 0 0 1 45 16 16) 'fill'))}}
$defs['SizeAll']     = @{lx='fleur';hx=16;hy=16;anim=$false;f={param($i) ,@((It (Xf (Poly $dbl) 0 0 1 0 16 16) 'fill'),(It (Xf (Poly $dbl) 0 0 1 90 16 16) 'fill'))}}
$defs['UpArrow']     = @{lx='center_ptr';hx=16;hy=3;anim=$false;f={param($i) ,@((It (Poly @(@(16,3),@(23,12),@(18.5,12),@(18.5,28),@(13.5,28),@(13.5,12),@(9,12))) 'fill'))}}
$defs['Hand']        = @{lx='hand2';hx=14;hy=3;anim=$false;f={param($i) ,@((It (RRect 20 13 4.4 8 2.2) 'fill'),(It (RRect 16.4 12 4.4 8 2.2) 'fill'),(It (RRect 5 15 5 9 2.5) 'fill'),(It (RRect 9 14 15 14 5) 'fill'),(It (RRect 11.5 3 5 15 2.5) 'fill'))}}

# ---------- generar ----------
$cols = 5; $cell = 120
$rows = [math]::Ceiling($defs.Count / $cols)
$sheet = New-Object System.Drawing.Bitmap ($cols*$cell),($rows*$cell)
$sg = [System.Drawing.Graphics]::FromImage($sheet)
$sg.Clear([System.Drawing.Color]::FromArgb(242,242,242))
$sg.InterpolationMode = 'HighQualityBicubic'
$font = New-Object System.Drawing.Font 'Segoe UI',9
$tb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(90,90,90))
$hot = [ordered]@{}
$n = 0
foreach($name in $defs.Keys){
  $d = $defs[$name]
  $hxs = @(); $hys = @()
  foreach($z in $sizes){ $hxs += [int][math]::Round($d.hx*$z/32.0); $hys += [int][math]::Round($d.hy*$z/32.0) }
  $nf = if($d.anim){ 12 } else { 1 }
  $frames = @()    # frames[f][sizeIndex]
  for($i=0;$i -lt $nf;$i++){
    $bs = @(); foreach($z in $sizes){ $bs += ,(Render (& $d.f $i) $d.hx $d.hy $z) }
    $frames += ,$bs
  }
  # Windows (tamanos 32, 48, 64 = indices 1..3)
  $curFrames = @()
  foreach($fr in $frames){ $curFrames += ,(Get-CurBytes @($fr[1],$fr[2],$fr[3]) @($hxs[1],$hxs[2],$hxs[3]) @($hys[1],$hys[2],$hys[3])) }
  if($d.anim){ Save-Ani $curFrames (Join-Path $winDir "glide-$name.ani") 4 }
  else { [System.IO.File]::WriteAllBytes((Join-Path $winDir "glide-$name.cur"),$curFrames[0]) }
  # Linux
  Save-XCursor $frames $hxs $hys 66 (Join-Path $linDir $d.lx)
  # macOS / PNG sueltos (64 px, punto activo en rejilla de 32)
  for($i=0;$i -lt $nf;$i++){
    $pn = if($d.anim){ "{0}-{1:00}.png" -f $name,$i } else { "$name.png" }
    $frames[$i][3].Save((Join-Path $pngDir $pn),[System.Drawing.Imaging.ImageFormat]::Png)
  }
  $hot[$name] = [ordered]@{ x32=$d.hx; y32=$d.hy; frames=$nf; linux=$d.lx }
  # vista previa
  $cx = ($n % $cols)*$cell; $cy = [math]::Floor($n / $cols)*$cell
  $sg.DrawImage($frames[0][2],$cx+12,$cy+6,96,96)
  $sg.DrawString($name,$font,$tb,$cx+8,$cy+100)
  foreach($fr in $frames){ foreach($b in $fr){ $b.Dispose() } }
  $n++
}
$sg.Dispose()
$sheet.Save((Join-Path $astDir 'preview.png'),[System.Drawing.Imaging.ImageFormat]::Png)
$hot | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $root 'macos\hotspots.json') -Encoding UTF8
Write-Output "Listo: $n cursores (ArtScale=$ArtScale)"
