<#
  Glide cursors - generador.
  Dibuja todos los cursores y exporta:
    windows/cursors/*.cur|*.ani   (Windows)
    linux/theme/cursors/*         (tema Xcursor para Linux)
    macos/png/*.png + hotspots.json
    assets/preview.png
  Uso (Windows PowerShell 5.1 o PowerShell 7 en Windows):
    powershell -ExecutionPolicy Bypass -File src\build.ps1 -ArtScale 0.75
    powershell -ExecutionPolicy Bypass -File src\build.ps1 -Variant orange -OutRoot dist\stage\orange
  ArtScale: tamano del dibujo dentro del lienzo (1.0 = grande, 0.75 = por defecto).
  Variant : color del puntero (graphite = por defecto; ver la tabla $variants mas abajo).
  OutRoot : carpeta de salida con la misma estructura que el repo. Sin ella, escribe en el repo.
  Spinner : diseno de los cursores de carga: dots (anillo de puntos con estela, por defecto) o ring (anillo).
  AnimatedArrows: ademas de glide-Arrow.cur (quieta), genera dos flechas animadas solo para Windows:
            glide-Arrow-flip.ani  gira una vez sobre su eje cada FlipEvery s (5 por defecto), punta fija, ~0,95 s
            glide-Arrow-spin.ani  gira SpinTurns vueltas (6) muy rapido con estela (efecto cono) cada SpinEvery s (8), ~1,5 s
            El instalador de Windows elige cual usar con -Arrow static|flip|spin.
#>
param(
  [double]$ArtScale = 0.75,
  [ValidateSet('graphite','orange','navy','light','violet','blue','green','rose','teal','red')][string]$Variant = 'graphite',
  [string]$OutRoot = '',
  [ValidateSet('dots','ring')][string]$Spinner = 'dots',
  [switch]$AnimatedArrows,
  [int]$FlipEvery = 5,
  [int]$SpinEvery = 8,
  [int]$SpinTurns = 6
)

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

# Variantes de color. fill = relleno del puntero, out = borde. Anadir una fila crea una variante nueva
# (y agregarla tambien al ValidateSet de arriba y a $Variants de src\package.ps1).
$variants = @{
  graphite = @{ name='Glide';        linux='Glide';        fill='#333333'; out='#FFFFFF' }
  orange   = @{ name='Glide Orange'; linux='Glide-Orange'; fill='#B85A38'; out='#FFFFFF'; ow=1.2 }
  navy     = @{ name='Glide Navy';   linux='Glide-Navy';   fill='#3D5A80'; out='#FFFFFF'; ow=0.5 }
  light    = @{ name='Glide Light';  linux='Glide-Light';  fill='#FFFFFF'; out='#1C1C1C' }
  violet   = @{ name='Glide Violet'; linux='Glide-Violet'; fill='#7B61FF'; out='#FFFFFF' }
  blue     = @{ name='Glide Blue';   linux='Glide-Blue';   fill='#0D99FF'; out='#FFFFFF' }
  green    = @{ name='Glide Green';  linux='Glide-Green';  fill='#14AE5C'; out='#FFFFFF' }
  rose     = @{ name='Glide Rose';   linux='Glide-Rose';   fill='#E8527A'; out='#FFFFFF' }
  teal     = @{ name='Glide Teal';   linux='Glide-Teal';   fill='#0E9AA7'; out='#FFFFFF' }
  red      = @{ name='Glide Red';    linux='Glide-Red';    fill='#E5484D'; out='#FFFFFF' }
}
$V = $variants[$Variant]
$outBase = $root
if ($OutRoot) { New-Item -ItemType Directory -Force $OutRoot | Out-Null; $outBase = (Resolve-Path $OutRoot).Path }
$winDir = Join-Path $outBase 'windows\cursors'
$linDir = Join-Path $outBase 'linux\theme\cursors'
$pngDir = Join-Path $outBase 'macos\png'
$astDir = Join-Path $outBase 'assets'
foreach($d in $winDir,$linDir,$pngDir,$astDir){ New-Item -ItemType Directory -Force $d | Out-Null }
Get-ChildItem $winDir,$linDir,$pngDir -File -ErrorAction SilentlyContinue | Remove-Item -Force

$ss = 8
$art = $ArtScale
$sizes = 24,32,48,64          # Linux usa todos; Windows usa 32, 48 y 64
$GP = 'System.Drawing.Drawing2D.GraphicsPath'
$dark   = [System.Drawing.ColorTranslator]::FromHtml($V.fill)   # relleno
$outCol = [System.Drawing.ColorTranslator]::FromHtml($V.out)    # borde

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
# Anillo de puntos con estela: la cabeza avanza 30 grados por cuadro (12 cuadros = vuelta completa)
function Dots($cx,$cy,$ringR,$rmax,$n,$o,$i){
  # ojo: PowerShell no distingue mayusculas, por eso el radio del anillo ($ringR) y el del punto ($dotR) tienen nombres distintos
  $items = @()
  for($k=0;$k -lt $n;$k++){
    $a = (($i-$k)*30) * [math]::PI / 180
    $dotR = $rmax * (1 - $k*0.78/$n)
    $items += (It (Ell ($cx+$ringR*[math]::Cos($a)) ($cy+$ringR*[math]::Sin($a)) $dotR) 'fill' 0 $o)
  }
  ,$items
}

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
    if($V.ow){ $ow += $V.ow }    # borde extra de la variante (por ejemplo un naranja con borde mas grueso)
    $sc += ,@{c=$c;s=$s2;k=$it.k;w=$it.w;ow=$ow}
  }
  # estela translucida (efecto cono del Spin): va debajo de todo y no lleva borde ni sombra
  foreach($x in $sc){ if($x.k -eq 'ghost'){
    $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb([int]$x.w,$dark))),$x.c)
    $g.DrawPath((MkPen ([System.Drawing.Color]::FromArgb([int]($x.w*0.8),$outCol)) (1.1*$ue)),$x.c)   # contorno fino para que se lea tambien sobre fondo oscuro
  } }
  foreach($x in $sc){
    if($x.k -eq 'ghost'){ continue }
    for($i=6;$i -ge 1;$i--){
      $pn = MkPen ([System.Drawing.Color]::FromArgb((10-$i),0,0,0)) (($x.ow+$i*1.2)*$ue)
      $g.DrawPath($pn,$x.s)
    }
  }
  foreach($x in $sc){ if($x.k -ne 'ghost'){ $g.DrawPath((MkPen $outCol ($x.ow*$ue)),$x.c) } }
  $br = New-Object System.Drawing.SolidBrush $dark
  foreach($x in $sc){
    if($x.k -eq 'fill'){ $g.FillPath($br,$x.c); $g.DrawPath((MkPen $dark (0.8*$ue)),$x.c) }
    elseif($x.k -eq 'line'){ $g.DrawPath((MkPen $dark ($x.w*$ue)),$x.c) }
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
function Save-Ani($frames,$file,$rate,$rates=$null){
  $body = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $body
  $a = [System.Text.Encoding]::ASCII
  $bw.Write($a.GetBytes('ACON'))
  $bw.Write($a.GetBytes('anih')); $bw.Write([uint32]36)
  $bw.Write([uint32]36); $bw.Write([uint32]$frames.Count); $bw.Write([uint32]$frames.Count)
  $bw.Write([uint32]0); $bw.Write([uint32]0); $bw.Write([uint32]0); $bw.Write([uint32]0)
  $bw.Write([uint32]$rate); $bw.Write([uint32]1)
  # tiempos por cuadro (en 1/60 s); sin esto todos los cuadros duran $rate
  if ($rates) { $bw.Write($a.GetBytes('rate')); $bw.Write([uint32](4*$rates.Count)); foreach($rt in $rates){ $bw.Write([uint32]$rt) } }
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
      $chunks += ,@{s=$sizes[$si];w=$b.Width;h=$b.Height;hx=$hxs[$si];hy=$hys[$si];px=[XC]::Pixels($b);dl=$(if($delay -is [array]){$delay[$fi]}else{$delay})}
    }
  }
  $ms = New-Object System.IO.MemoryStream; $bw = New-Object System.IO.BinaryWriter $ms
  $bw.Write([uint32]1920295768); $bw.Write([uint32]16); $bw.Write([uint32]65536); $bw.Write([uint32]$chunks.Count)  # "Xcur", 16, 0x10000
  $off = 16 + 12*$chunks.Count
  foreach($c in $chunks){ $bw.Write($XT); $bw.Write([uint32]$c.s); $bw.Write([uint32]$off); $off += 36 + $c.px.Length }
  foreach($c in $chunks){
    $bw.Write([uint32]36); $bw.Write($XT); $bw.Write([uint32]$c.s); $bw.Write([uint32]1)
    $bw.Write([uint32]$c.w); $bw.Write([uint32]$c.h); $bw.Write([uint32]$c.hx); $bw.Write([uint32]$c.hy); $bw.Write([uint32]$c.dl)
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
# Giro 3D de la flecha sobre su propio eje (la linea que sale de la punta): la punta no se mueve.
function FlipPts($deg){
  $c = [math]::Cos($deg*[math]::PI/180)
  if([math]::Abs($c) -lt 0.07){ $c = 0.07 * $(if($c -lt 0){-1}else{1}) }      # de canto: nunca una linea de ancho cero
  $ax = 11.05; $ay = 15.2; $len = [math]::Sqrt($ax*$ax+$ay*$ay); $ux=$ax/$len; $uy=$ay/$len; $nx=-$uy; $ny=$ux
  $res = @()
  foreach($q in $arrowPts){ $al=$q[0]*$ux+$q[1]*$uy; $pp=($q[0]*$nx+$q[1]*$ny)*$c; $res += ,@(($al*$ux+$pp*$nx),($al*$uy+$pp*$ny)) }
  ,$res
}
if ($Spinner -eq 'ring') {
  $defs['AppStarting'] = @{lx='left_ptr_watch';hx=3;hy=2;anim=$true;f={param($i) ,@((It (Arrow 3 2 0.8) 'fill'),(It (Arc 22.5 22.5 5.2 ($i*30) 270) 'line' 2.4))}}
  $defs['Wait']        = @{lx='watch';hx=16;hy=16;anim=$true;f={param($i) ,@((It (Arc 16 16 10 ($i*30) 270) 'line' 3.4))}}
} else {
  $defs['AppStarting'] = @{lx='left_ptr_watch';hx=3;hy=2;anim=$true;f={param($i) $a = @((It (Arrow 3 2 0.8) 'fill')); $a += (Dots 22.5 22.5 5.4 1.45 7 1.7 $i); ,$a}}
  $defs['Wait']        = @{lx='watch';hx=16;hy=16;anim=$true;f={param($i) ,(Dots 16 16 10 2.5 9 2.2 $i)}}
}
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
# fondo de la vista previa: oscuro para la variante clara, para que se vea
$bgCol  = if($Variant -eq 'light'){ [System.Drawing.Color]::FromArgb(43,43,47) } else { [System.Drawing.Color]::FromArgb(242,242,242) }
$lblCol = if($Variant -eq 'light'){ [System.Drawing.Color]::FromArgb(190,190,195) } else { [System.Drawing.Color]::FromArgb(90,90,90) }
$sg.Clear($bgCol)
$sg.InterpolationMode = 'HighQualityBicubic'
$font = New-Object System.Drawing.Font 'Segoe UI',9
$tb = New-Object System.Drawing.SolidBrush $lblCol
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
  if($d.anim){ Save-Ani $curFrames (Join-Path $winDir "glide-$name.ani") 4 $d.rates }
  else { [System.IO.File]::WriteAllBytes((Join-Path $winDir "glide-$name.cur"),$curFrames[0]) }
  # Linux
  $dly = if($d.delays){ $d.delays } else { 66 }
  Save-XCursor $frames $hxs $hys $dly (Join-Path $linDir $d.lx)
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
# ---------- flechas animadas: Flip y Spin (solo Windows, solo con -AnimatedArrows) ----------
if ($AnimatedArrows) {
  # Cada estilo define sus cuadros de giro (n), lo que dura cada cuadro (tick, en 1/60 s) y sus vueltas (turns).
  # Flip: 19 x 3/60 s = 0,95 s.  Spin: 44 x 2/60 s = 1,47 s a 30 cuadros por segundo.
  $zi = 1,2,3                                  # tamanos 32, 48 y 64 de $sizes
  $ahx = @(); $ahy = @()
  foreach($i2 in $zi){ $ahx += [int][math]::Round(4*$sizes[$i2]/32.0); $ahy += [int][math]::Round(3*$sizes[$i2]/32.0) }
  foreach($st in @(@{id='flip';every=$FlipEvery;n=19;tick=3;turns=1}, @{id='spin';every=$SpinEvery;n=44;tick=2;turns=$SpinTurns})){
    $aFrames = @(); $aRates = @()
    $nMotion = $st.n; $tick = $st.tick
    for($k=0;$k -le $nMotion;$k++){
      $t = $k / ($nMotion + 1)
      if($k -eq 0){ $theta = 0.0; $speed = 0.0 }
      elseif($st.id -eq 'flip'){ $theta = 360*(0.5-0.5*[math]::Cos([math]::PI*$t)); $speed = 0.0 }                          # una vuelta, arranca y frena suave
      else { $theta = 360*$st.turns*($t - [math]::Sin(2*[math]::PI*$t)/(2*[math]::PI)); $speed = 1-[math]::Cos(2*[math]::PI*$t) }   # varias vueltas; velocidad 0..2
      $step = 360*$st.turns*$speed/($nMotion+1)      # grados que avanza por cuadro (maximo ~96 con 6 vueltas: aun se ve el giro)
      $items = @()
      if($st.id -eq 'spin' -and $speed -gt 0.05){
        # El "cono": al girar rapido el ojo ve la silueta completa de la flecha (a todo su ancho), translucida,
        # con mas fuerza cuanto mas rapido va. Encima, dos copias retrasadas marcan hacia donde gira.
        $fa = [math]::Min(1,$speed)
        $items += (It (Xf (Poly $arrowPts) 4 3 1 0 0 0) 'ghost' ([int](150*$fa)))
        $items += (It (Xf (Poly (FlipPts ($theta - 1.2*$step))) 4 3 1 0 0 0) 'ghost' ([int](70*$fa)))
        $items += (It (Xf (Poly (FlipPts ($theta - 0.6*$step))) 4 3 1 0 0 0) 'ghost' ([int](100*$fa)))
      }
      $items += (It (Xf (Poly (FlipPts $theta)) 4 3 1 0 0 0) 'fill')
      $bs = @(); foreach($i2 in $zi){ $bs += ,(Render $items 4 3 $sizes[$i2]) }
      $aFrames += ,(Get-CurBytes $bs $ahx $ahy)
      foreach($b in $bs){ $b.Dispose() }
      $aRates += $(if($k -eq 0){ $st.every*60 } else { $tick })
    }
    Save-Ani $aFrames (Join-Path $winDir "glide-Arrow-$($st.id).ani") $tick $aRates
  }
}
$sg.Dispose()
$prevName = if($Variant -eq 'graphite'){ 'preview.png' } else { "preview-$Variant.png" }
$sheet.Save((Join-Path $astDir $prevName),[System.Drawing.Imaging.ImageFormat]::Png)
New-Item -ItemType Directory -Force (Join-Path $outBase 'macos') | Out-Null
$hot | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $outBase 'macos\hotspots.json') -Encoding UTF8

# Metadatos de la variante: los instaladores leen el nombre del tema de aqui.
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path $winDir 'variant.txt'),"Name=$($V.name)`nId=$Variant`n",$utf8)
New-Item -ItemType Directory -Force (Join-Path $outBase 'linux\theme') | Out-Null
$idx = "[Icon Theme]`nName=$($V.linux)`nComment=Cursores minimalistas con borde y sombra suave`nInherits=Adwaita`n"
[System.IO.File]::WriteAllText((Join-Path $outBase 'linux\theme\index.theme'),$idx,$utf8)
Write-Output "Listo: $n cursores, variante '$Variant' (ArtScale=$ArtScale)"
