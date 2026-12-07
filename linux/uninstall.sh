#!/bin/sh
# Quita el tema de cursores Glide del usuario actual.
set -eu

NAME="Glide"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/icons/$NAME"

# Si Glide era el tema activo, vuelve al valor por defecto del escritorio.
if command -v gsettings >/dev/null 2>&1; then
  for schema in org.gnome.desktop.interface org.cinnamon.desktop.interface; do
    cur=$(gsettings get "$schema" cursor-theme 2>/dev/null || true)
    [ "$cur" = "'$NAME'" ] && gsettings reset "$schema" cursor-theme >/dev/null 2>&1 || true
  done
  cur=$(gsettings get org.mate.peripherals-mouse cursor-theme 2>/dev/null || true)
  [ "$cur" = "'$NAME'" ] && gsettings reset org.mate.peripherals-mouse cursor-theme >/dev/null 2>&1 || true
fi

rm -rf "$DEST"
echo "Glide eliminado. En KDE o XFCE elige otro tema de cursores a mano."
