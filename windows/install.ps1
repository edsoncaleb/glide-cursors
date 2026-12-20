<#
  Instala el tema de cursores Glide para el usuario actual (no necesita administrador).
  Uso: doble clic en install.cmd, o:
       powershell -ExecutionPolicy Bypass -File install.ps1
  El nombre y el color del tema vienen de cursors\variant.txt (cada descarga trae una variante).
  -Arrow: static (por defecto), flip o spin. Flip: la flecha gira una vez cada pocos segundos con la punta
          fija. Spin: gira rapido con estela. Solo en las descargas de Releases.
          Ejemplo:  powershell -ExecutionPolicy Bypass -File install.ps1 -Size 95 -Arrow flip
  -Size: tamano en % sobre el normal (80, 90, 95, 100, 110 o 125). Solo en las descargas de Releases,
         que traen todos los tamanos; si no existe esa carpeta se usa el unico tamano disponible.
         Ejemplo:  powershell -ExecutionPolicy Bypass -File install.ps1 -Size 110
#>
param(
  [ValidateSet('80','90','95','100','110','125')][string]$Size = '100',
  [ValidateSet('static','flip','spin')][string]$Arrow = 'static'
)
$ErrorActionPreference = 'Stop'
$cursorsRoot = Join-Path $PSScriptRoot 'cursors'
$src   = if (Test-Path (Join-Path $cursorsRoot $Size)) { Join-Path $cursorsRoot $Size } else { $cursorsRoot }
$key   = 'HKCU:\Control Panel\Cursors'
$thk   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes'
$roles = 'Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand'

if (-not (Test-Path $cursorsRoot)) { throw "No encuentro la carpeta 'cursors' junto a este script." }

# Nombre del tema e id de la variante (por defecto: Glide / graphite)
$theme = 'Glide'; $id = 'graphite'
$vf = Join-Path $cursorsRoot 'variant.txt'
if (-not (Test-Path $vf)) { $vf = Join-Path $src 'variant.txt' }
if (Test-Path $vf) {
  foreach ($line in Get-Content $vf) {
    if ($line -match '^Name=(.+)$') { $theme = $Matches[1].Trim() }
    if ($line -match '^Id=([A-Za-z0-9_-]+)$') { $id = $Matches[1] }
  }
}

$root = Join-Path $env:LOCALAPPDATA 'GlideCursors'
$dest = Join-Path $root $id          # cada variante en su carpeta: se pueden cambiar sin pisarse
New-Item -ItemType Directory -Force $dest | Out-Null

# 1) Respaldo de tu configuracion actual (solo la primera vez)
$bk = Join-Path $root 'backup.json'
if (-not (Test-Path $bk)) {
  $cur = Get-ItemProperty $key
  $h = [ordered]@{}
  foreach ($r in $roles) { $h[$r] = [string]$cur.$r }
  $h['_Esquema'] = [string]$cur.'(default)'
  $h['_SchemeSource'] = [int]$cur.'Scheme Source'
  $tc = (Get-ItemProperty $thk -ErrorAction SilentlyContinue).ThemeChangesMousePointers
  $h['_ThemeChangesMousePointers'] = if ($null -eq $tc) { 1 } else { [int]$tc }
  $h | ConvertTo-Json | Set-Content $bk -Encoding UTF8
}

# 2) Copiar cursores a una carpeta propia
$files = @()
foreach ($r in $roles) {
  if ($r -eq 'Arrow' -and $Arrow -ne 'static') {
    # flecha animada (Flip o Spin): solo las descargas de Releases la traen
    $f = Get-Item (Join-Path $src "glide-Arrow-$Arrow.ani") -ErrorAction SilentlyContinue
    if (-not $f) { throw "Esta descarga no trae la flecha animada '$Arrow'." }
  } else {
    $f = Get-ChildItem $src -Filter "glide-$r.*" | Where-Object { $_.Extension -in '.cur','.ani' } | Select-Object -First 1
    if (-not $f) { throw "Falta el cursor glide-$r" }
  }
  Copy-Item $f.FullName (Join-Path $dest $f.Name) -Force
  $files += (Join-Path $dest $f.Name)
}

# 3) Registrar el esquema y seleccionarlo
$sk = "$key\Schemes"
if (-not (Test-Path $sk)) { New-Item $sk | Out-Null }
Set-ItemProperty $sk -Name $theme -Value ($files -join ',')
for ($i = 0; $i -lt $roles.Count; $i++) { Set-ItemProperty $key -Name $roles[$i] -Value $files[$i] }
Set-ItemProperty $key -Name '(Default)' -Value $theme
Set-ItemProperty $key -Name 'Scheme Source' -Value 1 -Type DWord

# 4) Evitar que un tema de Windows vuelva a poner los punteros anteriores
if (-not (Test-Path $thk)) { New-Item $thk | Out-Null }
Set-ItemProperty $thk -Name ThemeChangesMousePointers -Value 0 -Type DWord

# 5) Aplicar ahora
Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class GlideApply { [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, System.IntPtr c, uint d); }'
[GlideApply]::SystemParametersInfo(0x57, 0, [IntPtr]::Zero, 3) | Out-Null

# 6) Limpiar archivos sueltos de la version 1.0.0 (ya no se usan)
Get-ChildItem $root -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'glide-*' -and $_.Extension -in '.cur','.ani' } | Remove-Item -Force -ErrorAction SilentlyContinue

$sizeInfo = if ($src -ne $cursorsRoot) { " al $Size%" } else { "" }
if ($Arrow -ne 'static') { $sizeInfo += ", flecha $Arrow" }
Write-Host "$theme instalado$sizeInfo. Si no lo ves de inmediato, cierra sesion y vuelve a entrar."
Write-Host "Para cambiar de tamano o de color, vuelve a ejecutar el instalador. Para quitarlo todo: uninstall.cmd"
