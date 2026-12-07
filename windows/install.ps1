<#
  Instala el tema de cursores Glide para el usuario actual (no necesita administrador).
  Uso: doble clic en install.cmd, o:
       powershell -ExecutionPolicy Bypass -File install.ps1
#>
$ErrorActionPreference = 'Stop'
$theme = 'Glide'
$src   = Join-Path $PSScriptRoot 'cursors'
$dest  = Join-Path $env:LOCALAPPDATA 'GlideCursors'
$key   = 'HKCU:\Control Panel\Cursors'
$thk   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes'
$roles = 'Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand'

if (-not (Test-Path $src)) { throw "No encuentro la carpeta 'cursors' junto a este script." }
New-Item -ItemType Directory -Force $dest | Out-Null

# 1) Respaldo de tu configuracion actual (solo la primera vez)
$bk = Join-Path $dest 'backup.json'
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
  $f = Get-ChildItem $src -Filter "glide-$r.*" | Where-Object { $_.Extension -in '.cur','.ani' } | Select-Object -First 1
  if (-not $f) { throw "Falta el cursor glide-$r" }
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

Write-Host "Glide instalado. Si no lo ves de inmediato, cierra sesion y vuelve a entrar."
Write-Host "Para quitarlo: uninstall.cmd"
