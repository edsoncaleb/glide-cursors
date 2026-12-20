#!/bin/sh
# Instala el tema de cursores Glide para el usuario actual (sin sudo).
# Uso: ./install.sh [--no-apply]
#   --no-apply  solo copia el tema, no lo activa en el escritorio.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
# El nombre del tema (p. ej. Glide, Glide-Orange) viene de theme/index.theme
NAME=$(sed -n 's/^Name=//p' "$HERE/theme/index.theme" 2>/dev/null | head -n 1 | tr -d '\r')
[ -n "$NAME" ] || NAME="Glide"
SRC="$HERE/theme"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/icons/$NAME"
APPLY=1
[ "${1:-}" = "--no-apply" ] && APPLY=0

if [ ! -d "$SRC/cursors" ]; then
  echo "No encuentro $SRC/cursors" >&2
  exit 1
fi

rm -rf "$DEST"
mkdir -p "$DEST/cursors"
cp "$SRC/index.theme" "$DEST/index.theme"
cp "$SRC/cursors/"* "$DEST/cursors/"

# Los escritorios piden el mismo cursor con distintos nombres: creamos los alias.
link() {
  base=$1; shift
  for a in "$@"; do ln -sf "$base" "$DEST/cursors/$a"; done
}
link left_ptr default arrow top_left_arrow
link question_arrow help whats_this left_ptr_help
link left_ptr_watch progress half-busy 08e8e1c95fe2fc01f976f1e063a24ccd 3ecb610c1bf2410f44200f48c40d3599
link watch wait clock
link crosshair cross tcross cross_reverse diamond_cross
link xterm text ibeam
link pencil draw_pencil
link crossed_circle not-allowed forbidden no-drop circle 03b6e0fcb3499374a867c041f52298f0
link sb_v_double_arrow ns-resize row-resize size_ver v_double_arrow double_arrow n-resize s-resize top_side bottom_side 00008160000006810000408080010102
link sb_h_double_arrow ew-resize col-resize size_hor h_double_arrow e-resize w-resize left_side right_side 028006030e0e7ebffc7f7070c0600140
link bottom_right_corner nwse-resize size_fdiag se-resize nw-resize top_left_corner 38c5dff7c7b8962045400281044508d2
link bottom_left_corner nesw-resize size_bdiag sw-resize ne-resize top_right_corner c7088f0f3e6c8088236ef8e1e3e70000
link fleur move all-scroll size_all 4498f0e0c1937ffe01fd06f973665830 9081237383d90e509aa00f00170e968f
link center_ptr up-arrow
link hand2 pointer hand1 hand pointing_hand e29285e634086352946a0e7090d73106 9d800788f1b08800ae810202380a0822

echo "Tema copiado en: $DEST"

if [ "$APPLY" = 1 ]; then
  applied=0
  if command -v plasma-apply-cursortheme >/dev/null 2>&1; then
    plasma-apply-cursortheme "$NAME" >/dev/null 2>&1 && applied=1 || true
  fi
  if command -v gsettings >/dev/null 2>&1; then
    for schema in org.gnome.desktop.interface org.cinnamon.desktop.interface; do
      gsettings set "$schema" cursor-theme "$NAME" >/dev/null 2>&1 && applied=1 || true
    done
    gsettings set org.mate.peripherals-mouse cursor-theme "$NAME" >/dev/null 2>&1 && applied=1 || true
  fi
  if [ "$applied" = 1 ]; then
    echo "Activado. Si alguna app no lo muestra, cierra sesion y vuelve a entrar."
  else
    echo "No detecte GNOME, KDE, Cinnamon ni MATE. Elige 'Glide' a mano:"
    echo "  XFCE: Ajustes > Raton y panel tactil > Tema"
    echo "  Otros / X11: crea ~/.icons/default/index.theme con:"
    echo "    [Icon Theme]"
    echo "    Inherits=Glide"
  fi
fi
