#!/bin/bash
#  Chamado pelo hyprland.conf via:
#    exec-once = ~/.config/archrice/scripts/autostart.sh
#
#  Re-aplica o último wallpaper (ou sorteia um) e inicia a barra.

CACHE_WALL="$HOME/.cache/current_wallpaper"
SCRIPT="$HOME/.config/archrice/scripts/changewallpaper.sh"

# Comando que abre a sua barra (ajuste se você usa "qs -c NOME" ou "qs -p PASTA")
BARRA=(qs)

bash "$SCRIPT" "$HOME/.config/archrice/wallpapers/batman-black-judgment.3840x2160.mp4"

# Só depois das cores prontas, e sem abrir duas vezes
if ! pgrep -x 'qs|quickshell' &>/dev/null; then
    "${BARRA[@]}" >/dev/null 2>&1 &
    disown
fi
