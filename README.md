# Glide cursors

Tema de cursores minimalista: puntero gris oscuro `#333`, borde blanco y sombra suave. Incluye 15 estados (flecha, ayuda, ocupado, texto, mano, redimensionar, etc.) y dos animados (cargando).

![Vista previa](assets/preview.png)

> Inspirado en el estilo de punteros de las herramientas de diseño modernas. No está afiliado a ninguna marca.

| Sistema | Estado |
|---|---|
| Windows 10 / 11 | Instalador listo. Probado en Windows 11. |
| Linux | Tema Xcursor + instalador. Archivos validados; instalación probada de forma simulada, **aún no en un escritorio real**. |
| macOS | macOS no permite cursores del sistema sin herramientas de terceros. Se incluyen los PNG. Ver [macos/](macos/README.md). |

## Windows

**Instalar (2 minutos, sin administrador):**

1. Descarga **[glide-cursors-windows.zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-windows.zip)**.
2. Haz clic derecho en el zip → **Extraer todo...** y abre la carpeta resultante. No ejecutes el instalador desde dentro del zip: no funciona.
3. Doble clic en **`install.cmd`**.
   - Si Windows muestra "Windows protegió su equipo": pulsa **Más información → Ejecutar de todas formas**. Aparece porque el archivo viene de internet y no está firmado. Los scripts son texto plano y puedes leerlos antes (`install.ps1`).
4. Cuando diga "Glide instalado", pulsa una tecla. Si no ves el cambio de inmediato, cierra sesión y vuelve a entrar.

**Comprobar que quedó:** Configuración → Bluetooth y dispositivos → Mouse → *Configuración adicional del mouse* → pestaña **Punteros**. En "Esquema" debe aparecer **Glide**.

**Desinstalar:** doble clic en `uninstall.cmd`. Restaura tus cursores anteriores y el ajuste de temas.

**Qué hace el instalador** (todo dentro de tu usuario, no toca archivos del sistema):

- copia los cursores a `%LOCALAPPDATA%\GlideCursors`,
- guarda un respaldo de tus cursores actuales,
- crea y selecciona el esquema **Glide** en `HKCU\Control Panel\Cursors`,
- desactiva "Permitir que los temas cambien los punteros". Sin esto, un cambio de tema, fondo o color puede devolver la flecha anterior.

**Verificar la descarga (opcional):** cada release incluye `SHA256SUMS.txt`. En PowerShell: `Get-FileHash glide-cursors-windows.zip` debe coincidir.

Los `.cur` incluyen varios tamaños (32, 48 y 64 px), así que se ven bien con distintas escalas de pantalla. Si prefieres clonar el repo: `git clone https://github.com/edsoncaleb/glide-cursors.git` y usa la carpeta `windows`.

## Linux

```sh
cd linux
./install.sh
```

Copia el tema a `~/.local/share/icons/Glide` y lo activa en GNOME, KDE Plasma, Cinnamon y MATE. En XFCE u otros escritorios elígelo a mano (el script te dice cómo). Si alguna app no lo muestra, cierra sesión y vuelve a entrar.

Opciones: `./install.sh --no-apply` solo copia el tema. Para quitarlo: `./uninstall.sh`.

Tamaños incluidos: 24, 32, 48 y 64 px.

## macOS

Ver [macos/README.md](macos/README.md).

## Reconstruir o cambiar el tamaño

Todo se genera desde [`src/build.ps1`](src/build.ps1) (necesita Windows con PowerShell, por `System.Drawing`):

```powershell
powershell -ExecutionPolicy Bypass -File src\build.ps1 -ArtScale 0.75
```

`-ArtScale` controla qué tan grande se dibuja el puntero dentro del lienzo: `1.0` es grande, `0.75` es el valor por defecto, `0.6` es más pequeño. El script regenera `windows/cursors`, `linux/theme/cursors`, `macos/png` y `assets/preview.png`.

Para cambiar colores o formas, edita las definiciones al final de `build.ps1`.

## Estructura

```
windows/   instalador y cursores .cur/.ani
linux/     instalador y tema Xcursor
macos/     PNG y puntos activos (hotspots.json)
src/       generador
assets/    vista previa
```

## English (short)

Minimal cursor theme: dark `#333` pointer, white outline, soft shadow. 15 states, 2 animated.

- **Windows:** download `glide-cursors-windows.zip` from Releases, extract, run `install.cmd` (user-level, no admin; backs up your current cursors; `uninstall.cmd` restores them).
- **Linux:** run `linux/install.sh` (installs to `~/.local/share/icons/Glide`, activates on GNOME/KDE/Cinnamon/MATE). Not yet tested on a real desktop.
- **macOS:** no native support for system cursors; PNGs provided in `macos/`.
- **Rebuild:** `powershell -File src\build.ps1 -ArtScale 0.75` (Windows only).

## Licencia

MIT. Ver [LICENSE](LICENSE).
