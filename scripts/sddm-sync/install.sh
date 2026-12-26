#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
theme=/usr/share/sddm/themes/archrice
link=$theme/theme.conf.user
data=/var/lib/archrice-sync/theme.conf.user
units=$HOME/.config/systemd/user
[[ $EUID != 0 ]] || { echo 'Execute sem sudo.'; exit 1; }
if [[ ${1:-} == remove ]]; then
    systemctl --user disable --now archrice-wall.path || true
    systemctl --user stop archrice-wall.service || true
    if [[ $(readlink "$link" || true) == "$data" ]]; then sudo rm -- "$link"; fi
    sudo systemctl disable --now archrice-sync.socket || true
    echo 'Sincronização desativada. O tema volta ao theme.conf original.'
    exit
fi
for cmd in python3 ffmpeg systemd-sysusers; do command -v "$cmd" >/dev/null; done
[[ -f "$theme/Main.qml" ]] && grep -q 'config.Wallpaper' "$theme/Main.qml" || { echo 'Tema Archrice não encontrado ou incompatível.'; exit 1; }
if [[ -e "$link" || -L "$link" ]]; then
    [[ $(readlink "$link" || true) == "$data" ]] || { echo 'Já existe um theme.conf.user diferente.'; exit 1; }
fi
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
sed "s/OWNER_UID/$(id -u)/" archrice-sync.socket > "$temp/archrice-sync.socket"
echo 'u archrice-sync - "Archrice SDDM publisher" /var/lib/archrice-sync /usr/bin/nologin' > "$temp/archrice-sync.conf"
sudo install -Dm644 "$temp/archrice-sync.conf" /etc/sysusers.d/archrice-sync.conf
sudo systemd-sysusers /etc/sysusers.d/archrice-sync.conf
sudo install -Dm644 publish.py /usr/local/lib/archrice-sync/publish.py
sudo install -m644 archrice-sync@.service "$temp/archrice-sync.socket" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now archrice-sync.socket
install -Dm644 send.py "$HOME/.local/lib/archrice-sync/send.py"
mkdir -p "$units"
install -m644 archrice-wall.service archrice-wall.path "$units/"
systemctl --user daemon-reload
systemctl --user start archrice-wall.service || { journalctl --user -u archrice-wall.service -n 15 --no-pager; exit 1; }
test -s "$data"
if [[ ! -L "$link" ]]; then sudo ln -sT "$data" "$link"; fi
systemctl --user enable --now archrice-wall.path
echo 'Sincronização ativa. A sessão atual permanece aberta.'
