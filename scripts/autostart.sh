#!/bin/bash
#  Chamado pelo hyprland.conf via:
#    exec-once = ~/.config/archrice/scripts/autostart.sh
#
#  Re-aplica o último wallpaper (ou sorteia um) e inicia a barra.

CACHE_WALL="$HOME/.cache/current_wallpaper"
SCRIPT="$HOME/.config/archrice/scripts/changewallpaper.sh"

# Comando que abre a sua barra (ajuste se você usa "qs -c NOME" ou "qs -p PASTA")
BARRA=(qs)

last_wall=$(cat "$CACHE_WALL" 2>/dev/null)

if [ -f "$last_wall" ]; then
    bash "$SCRIPT" "$last_wall"
else
    bash "$SCRIPT"
fi

# Só depois das cores prontas, e sem abrir duas vezes
if ! pgrep -x 'qs|quickshell' &>/dev/null; then
    "${BARRA[@]}" >/dev/null 2>&1 &
    disown
fi
