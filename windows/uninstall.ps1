<#
  Quita Glide y devuelve los cursores que tenias antes.
  Uso: doble clic en uninstall.cmd, o:
       powershell -ExecutionPolicy Bypass -File uninstall.ps1
#>
$ErrorActionPreference = 'Stop'
$dest  = Join-Path $env:LOCALAPPDATA 'GlideCursors'
$key   = 'HKCU:\Control Panel\Cursors'
$thk   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes'
$bk    = Join-Path $dest 'backup.json'
$roles = 'Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand'

if (Test-Path $bk) {
  $h = Get-Content $bk -Raw | ConvertFrom-Json
  foreach ($r in $roles) { Set-ItemProperty $key -Name $r -Value ([string]$h.$r) }
  Set-ItemProperty $key -Name '(Default)' -Value ([string]$h._Esquema)
  Set-ItemProperty $key -Name 'Scheme Source' -Value ([int]$h._SchemeSource) -Type DWord
  Set-ItemProperty $thk -Name ThemeChangesMousePointers -Value ([int]$h._ThemeChangesMousePointers) -Type DWord
} else {
  # Sin respaldo: vuelve al esquema "Windows Aero" que trae el sistema
  $aero = @{
    Arrow='aero_arrow.cur'; Help='aero_helpsel.cur'; AppStarting='aero_working.ani'; Wait='aero_busy.ani'
    Crosshair=''; IBeam=''; NWPen='aero_pen.cur'; No='aero_unavail.cur'; SizeNS='aero_ns.cur'; SizeWE='aero_ew.cur'
    SizeNWSE='aero_nwse.cur'; SizeNESW='aero_nesw.cur'; SizeAll='aero_move.cur'; UpArrow='aero_up.cur'; Hand='aero_link.cur'
  }
  foreach ($r in $roles) {
    $v = if ($aero[$r]) { "%SystemRoot%\cursors\$($aero[$r])" } else { '' }
    Set-ItemProperty $key -Name $r -Value $v
  }
  Set-ItemProperty $key -Name '(Default)' -Value 'Windows Aero'
  Set-ItemProperty $key -Name 'Scheme Source' -Value 2 -Type DWord
  Set-ItemProperty $thk -Name ThemeChangesMousePointers -Value 1 -Type DWord
}

# Quita todos los esquemas Glide (uno por variante instalada)
$sk = "$key\Schemes"
if (Test-Path $sk) {
  foreach ($p in (Get-Item $sk).Property) {
    $v = [string](Get-ItemPropertyValue $sk -Name $p)
    if ($v -like '*\GlideCursors\*') { Remove-ItemProperty $sk -Name $p -ErrorAction SilentlyContinue }
  }
}

Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class GlideApply { [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, System.IntPtr c, uint d); }'
[GlideApply]::SystemParametersInfo(0x57, 0, [IntPtr]::Zero, 3) | Out-Null

if ((Split-Path $dest -Leaf) -eq 'GlideCursors') {
  try { Remove-Item $dest -Recurse -Force } catch { Write-Host "No pude borrar $dest (puede estar en uso). Borrala tras reiniciar sesion." }
}
Write-Host "Glide desinstalado (todas las variantes). Tus cursores anteriores fueron restaurados."
