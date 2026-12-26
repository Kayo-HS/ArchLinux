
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
 
# O swww foi renomeado para awww: usa o que estiver instalado
if command -v awww &>/dev/null; then
    WALL_BIN=awww
else
    WALL_BIN=swww
fi
 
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
 
    wal -i "$img" -n -q -e
}
 
# Segundos que um vídeo novo precisa para aparecer antes de remover o antigo.
# Se ainda piscar o fundo padrão ao trocar PARA vídeo, aumente (ex.: 2.0).
VIDEO_WARMUP=1.5
 
# Regra: o wallpaper novo entra ANTES de o antigo sair,
# assim nunca fica uma tela vazia mostrando o fundo padrão do Hyprland.
aplicar_wallpaper() {
    local old_mpv
    old_mpv=$(pgrep -x mpvpaper)
 
    if is_video "$1"; then
        mpvpaper -o "no-audio --loop" '*' "$1" >/dev/null 2>&1 &
        disown
 
        # Deixa o vídeo novo carregar por cima; só então tira o antigo
        sleep "$VIDEO_WARMUP"
        [ -n "$old_mpv" ] && kill $old_mpv 2>/dev/null
        pkill -x swww-daemon 2>/dev/null
        pkill -x awww-daemon 2>/dev/null
    else
        local transition=wipe
 
        if ! pgrep -x "$WALL_BIN-daemon" &>/dev/null; then
            "$WALL_BIN-daemon" >/dev/null 2>&1 &
            disown
 
            # Espera o daemon responder (em vez de um sleep fixo)
            local tries=0
            until "$WALL_BIN" query &>/dev/null; do
                sleep 0.05
                (( ++tries > 60 )) && break
            done
 
            # Daemon recém-criado: troca na hora, para não pintar de preto
            # por cima do vídeo que ainda está tocando embaixo
            transition=none
        fi
 
        "$WALL_BIN" img "$1" \
            --transition-type "$transition" \
            --transition-duration 1.2 \
            --transition-fps 60
 
        # Imagem já está na tela: agora sim remove o vídeo antigo
        if [ -n "$old_mpv" ]; then
            sleep 0.2
            kill $old_mpv 2>/dev/null
        fi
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