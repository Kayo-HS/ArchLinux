#!/bin/bash
#  Uso:
#    changewallpaper.sh            → sorteia um wallpaper
#    changewallpaper.sh ARQUIVO    → aplica o arquivo
#    changewallpaper.sh --cores    → só regera as cores do wallpaper atual
#    changewallpaper.sh --cores ARQUIVO → cores de um wallpaper já aplicado
#                                         (usado pela interface gráfica)
#
#  A barra (Theme.qml) lê ~/.cache/wal/colors.json e muda de cor sozinha.

DIR="$HOME/.config/archrice/wallpapers"
CACHE_WALL="$HOME/.cache/current_wallpaper"

is_video() {
    [[ "${1,,}" =~ \.(mp4|mkv|webm|mov)$ ]]
}

# Gera a paleta do pywal (de vídeos, usa um frame)
gerar_cores() {
    local img="$1"

    if is_video "$1"; then
        if ! command -v ffmpeg &>/dev/null; then
            echo "ffmpeg não encontrado — instale com: sudo pacman -S ffmpeg"
            return 1
        fi

        # Nome único por vídeo, para evitar o cache errado do pywal
        local base
        base=$(basename "${1%.*}" | tr -cs '[:alnum:]_-' '_')
        img="/tmp/wf_${base}.jpg"
        rm -f "$img"

        ffmpeg -ss 3 -i "$1" -frames:v 1 -y "$img" 2>/dev/null
        # Vídeo com menos de 3 segundos: usa o primeiro frame
        [ -s "$img" ] || ffmpeg -i "$1" -frames:v 1 -y "$img" 2>/dev/null

        if [ ! -s "$img" ]; then
            echo "Falha ao extrair frame — mantendo a última paleta."
            return 1
        fi
    fi

    wal -i "$img" -n -q
}

aplicar_wallpaper() {
    if is_video "$1"; then
        pkill -x swww-daemon 2>/dev/null
        pkill -x mpvpaper 2>/dev/null
        sleep 0.3

        mpvpaper -o "no-audio --loop" '*' "$1" >/dev/null 2>&1 &
        disown
    else
        pkill -x mpvpaper 2>/dev/null
        sleep 0.2

        if ! pgrep -x swww-daemon &>/dev/null; then
            swww-daemon >/dev/null 2>&1 &
            disown
            sleep 0.5
        fi

        swww img "$1" \
            --transition-type wipe \
            --transition-duration 1.2 \
            --transition-fps 60
    fi
}

if [ "$1" = "--cores" ]; then
    wall="${2:-$(cat "$CACHE_WALL" 2>/dev/null)}"
elif [ -n "$1" ]; then
    wall="$1"
else
    wall=$(find "$DIR" -type f \( \
        -iname "*.jpg"  -o \
        -iname "*.jpeg" -o \
        -iname "*.png"  -o \
        -iname "*.mp4"  \
    \) | shuf -n 1)
fi

if [ ! -f "$wall" ]; then
    echo "Erro: arquivo não encontrado → $wall"
    exit 1
fi

if [ "$1" != "--cores" ]; then
    echo "$wall" > "$CACHE_WALL"
    echo "Aplicando wallpaper: $(basename "$wall")"
    aplicar_wallpaper "$wall"
elif [ -n "$2" ]; then
    echo "$wall" > "$CACHE_WALL"    # para voltar igual depois de reiniciar
fi

gerar_cores "$wall" && echo "Cores atualizadas."