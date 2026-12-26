#!/bin/bash

# ==============================
# ARCHRICE - AUTOSTART
# ==============================

ARCHRICE="$HOME/.config/archrice"
CACHE_WALL="$HOME/.cache/current_wallpaper"
SCRIPT="$ARCHRICE/scripts/changewallpaper.sh"

# Wallpaper de emergência
DEFAULT_WALL="$ARCHRICE/wallpapers/batman-black-judgment.3840x2160.mp4"

# Quickshell
BARRA=(qs)

# ==============================
# RESTAURAR WALLPAPER
# ==============================

WALLPAPER=""

# Recupera o último wallpaper selecionado
if [[ -s "$CACHE_WALL" ]]; then
    WALLPAPER=$(<"$CACHE_WALL")
fi

# Caso o arquivo tenha sido removido ou não exista cache
if [[ ! -f "$WALLPAPER" ]]; then
    WALLPAPER="$DEFAULT_WALL"
fi

# Aplica o wallpaper e atualiza as cores
if [[ -f "$WALLPAPER" ]]; then
    bash "$SCRIPT" "$WALLPAPER"
fi

# ==============================
# INICIAR QUICKSHELL
# ==============================

if ! pgrep -x 'qs|quickshell' &>/dev/null; then
    "${BARRA[@]}" >/dev/null 2>&1 &
    disown
    qs -p "$HOME/.config/archrice/quickshell/kuro-wake.qml" >/dev/null 2>&1 &
    disown
fi
