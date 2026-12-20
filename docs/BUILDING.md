# Reconstruir, personalizar y publicar

Todo se genera con PowerShell desde [`src/build.ps1`](../src/build.ps1). Necesita **Windows** (Windows PowerShell 5.1 o PowerShell 7) porque dibuja con `System.Drawing`. Los scripts son ASCII puro a propósito: Windows PowerShell 5.1 lee mal el UTF-8 sin BOM.

## Generar una variante

```powershell
powershell -ExecutionPolicy Bypass -File src\build.ps1
```

Sin argumentos genera la variante por defecto (grafito) dentro del propio repo: `windows/cursors`, `linux/theme/cursors`, `macos/png`, `macos/hotspots.json` y `assets/preview.png`. Para no pisar esos archivos, usa `-OutRoot`:

```powershell
powershell -ExecutionPolicy Bypass -File src\build.ps1 -Variant orange -OutRoot dist\orange
```

| Parámetro | Qué hace |
|---|---|
| `-Variant` | Color: `graphite` (por defecto), `orange`, `navy`, `light`, `violet`, `blue`, `green`, `rose`, `teal`, `red`. |
| `-ArtScale` | Tamaño del dibujo dentro del lienzo. `0.75` por defecto; `1.0` es grande, `0.6` pequeño. Windows reescala cualquier cursor de archivo único a 32 px, así que lo que cambia el tamaño visible es el dibujo dentro del lienzo, no el tamaño del archivo. |
| `-OutRoot` | Carpeta de salida con la misma estructura que el repo. |
| `-Spinner` | `dots` (anillo de puntos con estela, por defecto) o `ring` (anillo liso). |
| `-AnimatedArrows` | Además de la flecha quieta, genera `glide-Arrow-flip.ani` y `glide-Arrow-spin.ani` (solo Windows). |
| `-FlipEvery`, `-SpinEvery` | Segundos de reposo entre animaciones (5 y 8 por defecto). |
| `-SpinTurns` | Vueltas del Spin (6 por defecto). |

### Añadir un color

Agrega una fila a la tabla `$variants` de `build.ps1` (nombre, relleno y borde; `ow` opcional para engrosar el borde) y su id al `ValidateSet` de `-Variant`. Para que salga en los releases, añádelo también a `$Variants` en `src/package.ps1` y a la tabla del README.

### Cambiar formas

Las definiciones de cada cursor están al final de `build.ps1` (rejilla de 32×32; `hx`/`hy` es el punto activo).

## Flechas animadas

Las dos usan los tiempos por cuadro del formato `.ani` de Windows: un primer cuadro de reposo que dura `-FlipEvery`/`-SpinEvery` segundos y unos cuadros de movimiento.

- **Flip:** 20 cuadros, 19 de movimiento a 3/60 s = 0,95 s. Una vuelta de 360° sobre el eje de la flecha, con arranque y frenada suaves. La punta no se mueve.
- **Spin:** 45 cuadros, 44 de movimiento a 2/60 s (30 cuadros por segundo) = 1,47 s. `-SpinTurns` vueltas con aceleración suave. El "cono" es la silueta completa de la flecha, translúcida, más dos copias retrasadas; crecen con la velocidad. El paso máximo por cuadro se mantiene por debajo de ~96° para que el giro siga siendo legible y no parezca ir hacia atrás.

## Empaquetar los zips de un release

```powershell
powershell -ExecutionPolicy Bypass -File src\package.ps1
```

Construye las 7 variantes, cada una en los 6 tamaños de Windows (80, 90, 95, 100, 110 y 125 %) y con las flechas animadas, y escribe en `dist\release\`:

- `glide-cursors-windows.zip` (grafito) y `glide-cursors-<color>-windows.zip`,
- lo mismo para `-linux.zip` y `-macos.zip`,
- `SHA256SUMS.txt`,

y actualiza `assets/variants.png`. Dentro de los zips los finales de línea se normalizan (`.sh` en LF y ejecutable; `.cmd` y `.ps1` en CRLF). `dist/` no se versiona. Tarda unos 10 minutos.

## Publicar un release

Los releases los construye y publica GitHub Actions ([`.github/workflows/release.yml`](../.github/workflows/release.yml)) al subir un tag `v*`:

1. Actualiza [`CHANGELOG.md`](../CHANGELOG.md) y crea `docs/releases/vX.Y.Z.md` con las notas (es el texto que aparece en la página del release).
2. Haz commit y push a `main`.
3. Crea y sube el tag:

   ```powershell
   git tag -a vX.Y.Z -m "Glide cursors vX.Y.Z"
   git push origin vX.Y.Z
   ```

El flujo ejecuta `src/package.ps1` en un runner de Windows y crea el release con todos los zips y `SHA256SUMS.txt`. Si fallara, puedes generar los zips en local con `package.ps1` y subirlos a mano en GitHub → Releases.
