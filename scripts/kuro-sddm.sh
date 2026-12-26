#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../sddm"
theme=/usr/share/sddm/themes/archrice
backup=$theme/Main.qml.pre-kuro
if [[ ${1:-} == restore ]]; then
    sudo install -m644 "$backup" "$theme/Main.qml"
    exit
fi
grep -q 'sddm.login(' Main.qml
grep -q 'KuroPrivacy {' Main.qml
if [[ ! -e "$backup" ]]; then
    sudo cp -p "$theme/Main.qml" "$backup"
fi
sudo install -Dm644 assets/kuro.gif "$theme/assets/kuro.gif"
sudo install -Dm644 widgets/KuroPrivacy.qml "$theme/widgets/KuroPrivacy.qml"
sudo install -m644 Main.qml "$theme/Main.qml.kuro-new"
sudo mv -f "$theme/Main.qml.kuro-new" "$theme/Main.qml"
echo "Tema atualizado. Nenhuma sessão reiniciada."
