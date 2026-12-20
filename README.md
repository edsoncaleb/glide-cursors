# Glide cursors

Tema de cursores minimalista: puntero oscuro con borde blanco y sombra suave. 15 estados (flecha, ayuda, ocupado, texto, mano, redimensionar, etc.), 7 colores, 6 tamaños en Windows y flechas animadas opcionales.

![Vista previa](assets/preview.png)

> Inspirado en el estilo de punteros de las herramientas de diseño modernas. No está afiliado a ninguna marca.

| Sistema | Estado |
|---|---|
| Windows 10 / 11 | Instalador listo. Probado en Windows 11. |
| Linux | Tema Xcursor + instalador. Archivos validados; instalación probada de forma simulada, **aún no en un escritorio real**. |
| macOS | macOS no permite cursores del sistema sin herramientas de terceros. Se incluyen los PNG. Ver [macos/](macos/README.md). |

## Descargar

Elige un color en [Releases](https://github.com/edsoncaleb/glide-cursors/releases/latest). La forma y los 15 estados son los mismos; solo cambia el relleno.

![Variantes de color](assets/variants.png)

| Variante | Relleno | Windows | Linux | macOS (PNG) |
|---|---|---|---|---|
| **Glide** (por defecto) | `#333333` | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-macos.zip) |
| Orange | `#B85A38` (borde más grueso) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-orange-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-orange-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-orange-macos.zip) |
| Navy | `#3D5A80` (azul índigo grisáceo) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-navy-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-navy-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-navy-macos.zip) |
| Violet | `#7B61FF` | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-violet-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-violet-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-violet-macos.zip) |
| Green | `#14AE5C` | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-green-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-green-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-green-macos.zip) |
| Rose | `#E8527A` | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-rose-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-rose-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-rose-macos.zip) |
| Light | `#FFFFFF` con borde oscuro | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-light-windows.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-light-linux.zip) | [zip](https://github.com/edsoncaleb/glide-cursors/releases/latest/download/glide-cursors-light-macos.zip) |

*Light* está pensado para fondos oscuros, donde un puntero oscuro se pierde.

**Cambiar de color:** descarga otra variante e instálala; no hace falta desinstalar antes. Cada una queda como su propio esquema en Windows (por ejemplo *Glide Orange*) y como su propio tema en Linux (*Glide-Orange*).

**Verificar la descarga (opcional):** cada release incluye `SHA256SUMS.txt`. En PowerShell: `Get-FileHash glide-cursors-windows.zip` debe coincidir.

## Windows

**Instalar (2 minutos, sin administrador):**

1. Descarga el zip de Windows del color que quieras (tabla de arriba).
2. Haz clic derecho en el zip → **Extraer todo...** y abre la carpeta resultante. No ejecutes el instalador desde dentro del zip: no funciona.
3. Doble clic en **`install.cmd`**. Te pregunta el **tamaño** y la **flecha** (ver abajo); si no eliges, usa el tamaño normal y la flecha quieta.
   - Si Windows muestra "Windows protegió su equipo": pulsa **Más información → Ejecutar de todas formas**. Aparece porque el archivo viene de internet y no está firmado. Los scripts son texto plano y puedes leerlos antes (`install.ps1`).
4. Cuando diga "instalado", pulsa una tecla. Si no ves el cambio de inmediato, cierra sesión y vuelve a entrar.

**Comprobar que quedó:** Configuración → Bluetooth y dispositivos → Mouse → *Configuración adicional del mouse* → pestaña **Punteros**. En "Esquema" debe aparecer **Glide** (o el de la variante, por ejemplo *Glide Orange*).

### Tamaño

El instalador ofrece **80%, 90%, 95%, 100% (normal), 110% y 125%**. Está pensado para ajustar fino: el control de tamaño de Windows (Configuración → Accesibilidad → Puntero del mouse) salta en pasos grandes (32 → 48 px, un +50%) y el siguiente tamaño ya queda enorme. Si el cursor te queda chico o grande, vuelve a ejecutar `install.cmd` y elige otro; no hace falta desinstalar.

Sin menú: `powershell -ExecutionPolicy Bypass -File install.ps1 -Size 110`.

### Flechas animadas

Casi todo el tiempo la flecha está quieta y de vez en cuando hace una animación. Opcionales, solo en Windows:

- **Flip:** gira una vez sobre su propio eje, con la punta fija (cada 5 s, ~0,95 s).
- **Spin:** gira seis vueltas muy rápido, dejando una estela translúcida que se lee como un cono (cada 8 s, ~1,5 s).

Se eligen en el segundo menú de `install.cmd`, o con `-Arrow flip` / `-Arrow spin`. Algunos programas dibujan su propio cursor y no lo animarán. Para volver a la flecha quieta, vuelve a ejecutar el instalador y elige la primera opción.

### Desinstalar

Doble clic en `uninstall.cmd`. Restaura tus cursores anteriores y el ajuste de temas.

### Qué hace el instalador

Todo dentro de tu usuario; no toca archivos del sistema.

- copia los cursores a `%LOCALAPPDATA%\GlideCursors\<variante>`,
- guarda un respaldo de tus cursores actuales (solo la primera vez, así `uninstall` siempre devuelve los originales),
- crea y selecciona el esquema de la variante (**Glide**, **Glide Orange**, ...) en `HKCU\Control Panel\Cursors`,
- desactiva "Permitir que los temas cambien los punteros". Sin esto, un cambio de tema, fondo o color puede devolver la flecha anterior.

Los `.cur` incluyen varios tamaños (32, 48 y 64 px), así que se ven bien con distintas escalas de pantalla. Si clonas el repo en vez de bajar el zip, solo trae el tamaño normal y la flecha quieta; para el resto usa el zip de Releases o [reconstruye](docs/BUILDING.md).

## Linux

Descarga el zip de Linux, extrae y, en una terminal dentro de la carpeta:

```sh
sh install.sh
```

Copia el tema a `~/.local/share/icons/Glide` (o `Glide-Orange`, etc. según la variante) y lo activa en GNOME, KDE Plasma, Cinnamon y MATE. En XFCE u otros escritorios elígelo a mano (el script te dice cómo). Si alguna app no lo muestra, cierra sesión y vuelve a entrar.

Opciones: `sh install.sh --no-apply` solo copia el tema. Para quitarlo: `sh uninstall.sh`. Tamaños incluidos: 24, 32, 48 y 64 px. Si clonas el repo, usa la carpeta `linux/`. Las animaciones no existen en Linux.

## macOS

No hay instalador (macOS no permite cursores del sistema sin herramientas de terceros). Ver [macos/README.md](macos/README.md).

## Personalizar y reconstruir

Otros colores, tamaños intermedios, velocidad de las animaciones y cómo se genera un release: ver **[docs/BUILDING.md](docs/BUILDING.md)**.

## Estructura

```
windows/   instalador y cursores .cur/.ani
linux/     instalador y tema Xcursor
macos/     PNG y puntos activos (hotspots.json)
src/       generador (build.ps1) y empaquetador (package.ps1)
docs/      guía para reconstruir y notas de cada release
assets/    imágenes del README
.github/   flujo que construye y publica los releases
```

Historial de cambios: [CHANGELOG.md](CHANGELOG.md).

## English (short)

Minimal cursor theme: dark pointer, white outline, soft shadow. 15 states, 2 animated loading cursors, 7 colors (graphite, orange, navy, violet, green, rose, and a light one for dark backgrounds). Pick one from the latest [Release](https://github.com/edsoncaleb/glide-cursors/releases/latest): `glide-cursors-<color>-windows.zip`, `-linux.zip` or `-macos.zip` (the default graphite one has no color in its name).

- **Windows:** extract the zip and run `install.cmd` (user-level, no admin). It asks for a size (80%–125%) and an arrow style: still, *Flip* (turns once around its axis every few seconds) or *Spin* (fast spin with a motion trail). It backs up your current cursors; `uninstall.cmd` restores them. To switch color, size or arrow, just run another installer.
- **Linux:** extract the zip and run `sh install.sh` (installs to `~/.local/share/icons/Glide`, activates on GNOME/KDE/Cinnamon/MATE). Not yet tested on a real desktop.
- **macOS:** no native support for system cursors; PNGs provided.
- **Rebuild / customize:** [docs/BUILDING.md](docs/BUILDING.md) (Windows only, needs PowerShell).

## Licencia

MIT. Ver [LICENSE](LICENSE).
