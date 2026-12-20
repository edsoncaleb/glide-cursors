<#
  Glide cursors - empaquetador de releases.
  Construye cada variante de color y genera, en dist\release\:
    glide-cursors-windows.zip            (variante por defecto, graphite)
    glide-cursors-<variante>-windows.zip (las demas)
    ... lo mismo para -linux.zip y -macos.zip
    SHA256SUMS.txt
  Ademas actualiza assets\variants.png (comparativa de colores para el README).
  Uso:
    powershell -ExecutionPolicy Bypass -File src\package.ps1
    powershell -ExecutionPolicy Bypass -File src\package.ps1 -Variants orange,navy
  Requiere Windows con PowerShell 5.1+ (.NET 4.7.2+) por System.Drawing y System.IO.Compression.
#>
param(
  [string[]]$Variants = @('graphite','orange','navy','violet','green','rose','light'),
  [double]$ArtScale = 0.75,
  [string]$RepoUrl = 'https://github.com/edsoncaleb/glide-cursors'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root  = Split-Path $PSScriptRoot -Parent
$dist  = Join-Path $root 'dist'
$stage = Join-Path $dist 'stage'
$rel   = Join-Path $dist 'release'
$list  = @($Variants | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$pcts  = 80,90,95,100,110,125     # tamanos del zip de Windows, en % sobre el normal (100)
# Limpia solo lo que este script genera (conserva, por ejemplo, dist\release\RELEASE_NOTES.md)
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force $stage,$rel | Out-Null
Get-ChildItem $rel -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -eq '.zip' -or $_.Name -eq 'SHA256SUMS.txt' } | Remove-Item -Force

$cap = [System.Globalization.CultureInfo]::InvariantCulture.TextInfo
function Cap($s) { $cap.ToTitleCase($s) }
$utf8 = New-Object System.Text.UTF8Encoding($false)

# ---- zip con finales de linea normalizados y .sh ejecutable ----
function New-ReleaseZip($zipPath, $topDir, $entries) {
  # entries: @{ src = ruta; as = ruta dentro del zip; eol = 'lf'|'crlf'|'keep'; exec = $true|$false }
  $fs = [System.IO.File]::Create($zipPath)
  $zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
  foreach ($e in $entries) {
    $name = ($topDir + '/' + ($e.as -replace '\\','/'))
    $entry = $zip.CreateEntry($name, [System.IO.Compression.CompressionLevel]::Optimal)
    if ($e.exec) { $entry.ExternalAttributes = (0x81ED -shl 16) }   # -rwxr-xr-x
    if ($e.eol -eq 'keep') { $bytes = [System.IO.File]::ReadAllBytes($e.src) }
    else {
      $t = [System.IO.File]::ReadAllText($e.src) -replace "`r`n","`n"
      if ($e.eol -eq 'crlf') { $t = $t -replace "`n","`r`n" }
      $bytes = $utf8.GetBytes($t)
    }
    $s = $entry.Open(); $s.Write($bytes, 0, $bytes.Length); $s.Dispose()
  }
  $zip.Dispose(); $fs.Close()
}
function Files($dir, $prefix, $eol) {
  Get-ChildItem $dir -File | ForEach-Object { @{ src = $_.FullName; as = "$prefix/$($_.Name)"; eol = $eol; exec = $false } }
}

$hashes = @()
$tiles  = @()
foreach ($v in $list) {
  Write-Host "== $v =="
  $out = Join-Path $stage $v
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build.ps1') -Variant $v -OutRoot $out -ArtScale $ArtScale -AnimatedArrows | Out-Host
  if ($LASTEXITCODE -ne 0) { throw "Fallo la construccion de $v" }
  # Tamanos para Windows: porcentaje sobre el tamano normal (100). El 100 es el que acaba de construirse.
  $dirs = @{ 100 = $out }
  foreach ($p in $pcts) {
    if ($p -eq 100) { continue }
    $d = Join-Path $stage "$v-$p"
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build.ps1') -Variant $v -OutRoot $d -ArtScale ($ArtScale * $p / 100) -AnimatedArrows | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Fallo la construccion de $v al $p%" }
    $dirs[$p] = $d
  }

  $theme = (Get-Content (Join-Path $out 'windows\cursors\variant.txt') | Where-Object { $_ -like 'Name=*' }) -replace '^Name=',''
  $suffix = if ($v -eq 'graphite') { '' } else { "-$v" }
  $label  = if ($v -eq 'graphite') { 'Glide' } else { "Glide-$(Cap $v)" }
  $tiles += @{ id = $v; theme = $theme; dir = $out }

  # ---- Windows ----
  $e = @()
  foreach ($f in 'install.cmd','uninstall.cmd') { $e += @{ src = (Join-Path $root "windows\$f"); as = $f; eol = 'crlf'; exec = $false } }
  foreach ($f in 'install.ps1','uninstall.ps1') { $e += @{ src = (Join-Path $root "windows\$f"); as = $f; eol = 'crlf'; exec = $false } }
  $e += @{ src = (Join-Path $root 'LICENSE'); as = 'LICENSE'; eol = 'lf'; exec = $false }
  $leeme = Join-Path $out 'LEEME-windows.txt'
  $txt = @"
$theme - cursores para Windows

INSTALAR
1. Extrae este zip (clic derecho > Extraer todo). No lo ejecutes desde dentro del zip.
2. Doble clic en install.cmd.
   Si Windows muestra "Windows protegio su equipo": Mas informacion > Ejecutar de todas formas.
   (Aparece porque el archivo viene de internet y no esta firmado. Los scripts son texto plano.)
3. Si no ves el cambio de inmediato, cierra sesion y vuelve a entrar.

TAMANO: el instalador te deja elegir entre 80% y 125% (100% = normal). Si te queda grande o
chico, vuelve a ejecutar install.cmd y elige otro; no hace falta desinstalar antes.
FLECHA: ademas de la clasica (quieta) puedes elegir dos animadas, que giran cada pocos segundos:
  Flip = gira una vez sobre su eje con la punta fija; Spin = gira rapido dejando una estela.
CAMBIAR DE COLOR: descarga otra variante e instalala; no hace falta desinstalar antes.
DESINSTALAR: doble clic en uninstall.cmd (restaura tus cursores anteriores).

No necesita administrador. Todo queda dentro de tu usuario.
Mas colores y codigo: $RepoUrl
"@
  [System.IO.File]::WriteAllText($leeme, ($txt -replace "`r`n","`n"), $utf8)
  $e += @{ src = $leeme; as = 'LEEME.txt'; eol = 'crlf'; exec = $false }
  $e += @{ src = (Join-Path $out 'windows\cursors\variant.txt'); as = 'cursors/variant.txt'; eol = 'lf'; exec = $false }
  foreach ($p in $pcts) {
    $e += (Files (Join-Path $dirs[$p] 'windows\cursors') "cursors/$p" 'keep' | Where-Object { $_.as -notlike '*/variant.txt' })
  }
  New-ReleaseZip (Join-Path $rel "glide-cursors$suffix-windows.zip") "$label-Windows" $e

  # ---- Linux ----
  $e = @()
  $e += @{ src = (Join-Path $root 'linux\install.sh');   as = 'install.sh';   eol = 'lf'; exec = $true }
  $e += @{ src = (Join-Path $root 'linux\uninstall.sh'); as = 'uninstall.sh'; eol = 'lf'; exec = $true }
  $e += @{ src = (Join-Path $root 'LICENSE'); as = 'LICENSE'; eol = 'lf'; exec = $false }
  $leeme = Join-Path $out 'LEEME-linux.txt'
  $txt = @"
$theme - cursores para Linux (tema Xcursor)

INSTALAR (sin sudo)
1. Extrae este zip.
2. En una terminal, dentro de la carpeta:   sh install.sh
   Copia el tema a ~/.local/share/icons y lo activa en GNOME, KDE Plasma, Cinnamon y MATE.
   En XFCE u otros escritorios, elige el tema a mano (el script te dice como).
   Solo copiar sin activar:   sh install.sh --no-apply
3. Si alguna app no lo muestra, cierra sesion y vuelve a entrar.

DESINSTALAR:   sh uninstall.sh   (quita todas las variantes Glide)

Aviso: probado de forma simulada, aun no en un escritorio Linux real.
Mas colores y codigo: $RepoUrl
"@
  [System.IO.File]::WriteAllText($leeme, ($txt -replace "`r`n","`n"), $utf8)
  $e += @{ src = $leeme; as = 'LEEME.txt'; eol = 'lf'; exec = $false }
  $e += @{ src = (Join-Path $out 'linux\theme\index.theme'); as = 'theme/index.theme'; eol = 'lf'; exec = $false }
  $e += (Files (Join-Path $out 'linux\theme\cursors') 'theme/cursors' 'keep')
  New-ReleaseZip (Join-Path $rel "glide-cursors$suffix-linux.zip") "$label-Linux" $e

  # ---- macOS (PNG) ----
  $e = @()
  $e += @{ src = (Join-Path $root 'macos\README.md'); as = 'README.md'; eol = 'lf'; exec = $false }
  $e += @{ src = (Join-Path $out 'macos\hotspots.json'); as = 'hotspots.json'; eol = 'lf'; exec = $false }
  $e += @{ src = (Join-Path $root 'LICENSE'); as = 'LICENSE'; eol = 'lf'; exec = $false }
  $e += (Files (Join-Path $out 'macos\png') 'png' 'keep')
  New-ReleaseZip (Join-Path $rel "glide-cursors$suffix-macos.zip") "$label-macOS-PNG" $e
}

# ---- sumas de verificacion ----
foreach ($z in Get-ChildItem $rel -Filter *.zip | Sort-Object Name) {
  $hashes += ((Get-FileHash $z.FullName -Algorithm SHA256).Hash.ToLower() + '  ' + $z.Name)
}
[System.IO.File]::WriteAllText((Join-Path $rel 'SHA256SUMS.txt'), (($hashes -join "`n") + "`n"), $utf8)

# ---- comparativa de colores para el README ----
$cols = 'Arrow.png','Hand.png','IBeam.png','Wait-00.png'
$cw = 78; $rowH = 84; $labelW = 118
$bmp = New-Object System.Drawing.Bitmap ($labelW + $cw*$cols.Count + 8), ($rowH*$tiles.Count + 8)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.Clear([System.Drawing.Color]::FromArgb(242,242,242))
$g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'
$font = New-Object System.Drawing.Font 'Segoe UI',10
for ($r = 0; $r -lt $tiles.Count; $r++) {
  $t = $tiles[$r]; $y = 4 + $r*$rowH
  $isLight = ($t.id -eq 'light')
  $bg = if ($isLight) { [System.Drawing.Color]::FromArgb(43,43,47) } else { [System.Drawing.Color]::FromArgb(250,250,250) }
  $g.FillRectangle((New-Object System.Drawing.SolidBrush $bg), 4, $y, ($bmp.Width-8), ($rowH-6))
  $fg = if ($isLight) { [System.Drawing.Color]::FromArgb(225,225,230) } else { [System.Drawing.Color]::FromArgb(60,60,60) }
  $g.DrawString($t.theme, $font, (New-Object System.Drawing.SolidBrush $fg), 12, ($y + 26))
  for ($c = 0; $c -lt $cols.Count; $c++) {
    $p = Join-Path $t.dir ("macos\png\" + $cols[$c])
    $img = [System.Drawing.Image]::FromFile($p)
    $g.DrawImage($img, ($labelW + $c*$cw), ($y + 5), 68, 68)
    $img.Dispose()
  }
}
$g.Dispose()
$bmp.Save((Join-Path $root 'assets\variants.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $stage -Recurse -Force
Write-Host ""
Write-Host "Listo. Archivos en: $rel"
Get-ChildItem $rel | Select-Object Name, @{n='KB';e={[math]::Round($_.Length/1KB)}} | Format-Table -AutoSize | Out-Host
