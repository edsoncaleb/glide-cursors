# Historial de cambios

## 1.1.0

- **7 colores:** Glide (grafito, por defecto), Orange, Navy, Violet, Green, Rose y Light. Cada uno es una descarga aparte y se puede cambiar sin desinstalar.
- **Tamaños en Windows:** el instalador ofrece 80%, 90%, 95%, 100%, 110% y 125%, porque el control de Windows salta de 32 a 48 px (+50%).
- **Flechas animadas en Windows:** *Flip* (gira una vez sobre su eje con la punta fija, ~0,95 s) y *Spin* (seis vueltas rápidas con estela, ~1,5 s). Opcionales, en un segundo menú del instalador.
- **Cursores de carga con puntos:** anillo de puntos con estela en vez del anillo liso (`-Spinner ring` para el anterior).
- **Instalador de Windows:** una carpeta y un esquema por variante; actualizar desde 1.0.0 limpia los archivos viejos y conserva el respaldo de tus cursores originales.
- **Linux:** el nombre del tema viene del paquete (`Glide`, `Glide-Orange`, ...) y `uninstall.sh` quita todas las variantes.
- **Generador:** `build.ps1` con `-Variant`, `-OutRoot`, `-Spinner`, `-AnimatedArrows`; nuevo `package.ps1` que genera todos los zips y `SHA256SUMS.txt`.
- **Releases automáticos:** al subir un tag `v*`, GitHub Actions construye y publica los zips.

## 1.0.0

- Primera versión: 15 estados de cursor (2 animados), instalador para Windows, tema Xcursor con instalador para Linux y PNG para macOS.
