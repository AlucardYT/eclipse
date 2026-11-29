#!/usr/bin/env bash
set -e
aqui="$(cd "$(dirname "$0")" && pwd)"
tema=/usr/share/sddm/themes/eclipse-espaco
sudo install -d "$tema"
for f in Main.qml metadata.desktop theme.conf; do
    sudo install -m644 "$aqui/tema/$f" "$tema/$f"
done
scheme="$HOME/.local/state/eclipse/scheme.json"
[ -f "$scheme" ] && "$HOME/.config/eclipse/hooks.d/sddm" "$scheme"
"$HOME/.local/bin/ligar-sddm"
