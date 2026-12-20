@echo off
set SZ=100
set AR=static
rem Solo las descargas de Releases traen varios tamanos (carpetas cursors\80, 90, ...) y flechas animadas.
if not exist "%~dp0cursors\100\" goto arrow

echo.
echo  Tamano del cursor (puedes cambiarlo despues volviendo a ejecutar este instalador):
echo    1) 80%%   muy pequeno
echo    2) 90%%   pequeno
echo    3) 95%%
echo    4) 100%%  normal (recomendado)
echo    5) 110%%  grande
echo    6) 125%%  muy grande
echo.
choice /c 123456 /n /t 20 /d 4 /m "Elige 1-6 (si no eliges, en 20 segundos se usa 100%%): "
if errorlevel 1 set SZ=80
if errorlevel 2 set SZ=90
if errorlevel 3 set SZ=95
if errorlevel 4 set SZ=100
if errorlevel 5 set SZ=110
if errorlevel 6 set SZ=125

:arrow
if not exist "%~dp0cursors\100\glide-Arrow-flip.ani" goto run
echo.
echo  Flecha:
echo    1) Quieta (clasica, recomendada)
echo    2) Flip - cada pocos segundos gira una vez sobre su eje, con la punta fija
echo    3) Spin - cada pocos segundos gira rapido dejando una estela (efecto cono)
echo.
choice /c 123 /n /t 20 /d 1 /m "Elige 1-3 (si no eliges, en 20 segundos se usa la quieta): "
if errorlevel 1 set AR=static
if errorlevel 2 set AR=flip
if errorlevel 3 set AR=spin

:run
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Size %SZ% -Arrow %AR%
echo.
pause
