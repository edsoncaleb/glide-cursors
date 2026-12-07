# Glide en macOS

macOS no tiene una forma oficial de cambiar los cursores del sistema, así que **no hay instalador** para macOS. Lo que sí hay aquí:

- `png/`: cada cursor a 64 px (pensado para 32 pt a 2x). Los animados (`AppStarting`, `Wait`) vienen en 12 cuadros numerados.
- `hotspots.json`: el punto activo de cada cursor, en una rejilla de 32 px. Para los PNG de 64 px, multiplica por 2.

## Opción: herramientas de terceros

Existen herramientas de terceros, como Mousecape, que permiten aplicar cursores propios en macOS. Su compatibilidad con las versiones recientes de macOS cambia con cada actualización y **no probé Glide con ninguna**. Si la usas, importa los PNG y asigna los puntos activos de `hotspots.json`.

Si logras hacerlo funcionar y quieres compartir un paquete listo, las contribuciones son bienvenidas.

## Correspondencia de nombres

| Archivo | Cursor de macOS (aprox.) |
|---|---|
| `Arrow` | Flecha |
| `IBeam` | Texto |
| `Hand` | Mano (enlace) |
| `Crosshair` | Cruz |
| `No` | No permitido |
| `SizeNS` / `SizeWE` | Redimensionar vertical / horizontal |
| `SizeAll` | Mover |
| `Wait` / `AppStarting` | Ocupado / cargando |
