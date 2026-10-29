#!/usr/bin/env bash
# Desfaz o migrar-de-caelestia.sh: volta o pacote antigo (mesmos arquivos do midnight),
# as pastas ~/.config|state|cache|share/caelestia, o shell antigo, os atalhos do Hyprland
# e os serviços caelestia-*. Os arquivos dos plugins do Eclipse ficam (desligados).
# ECLIPSE_MIGRAR_TESTE=1 só mostra os comandos de sistema.
set -euo pipefail

GUARDA="$HOME/.local/share/eclipse-migracao"
TESTE="${ECLIPSE_MIGRAR_TESTE:-0}"

sis() {
    if [ "$TESTE" = 1 ]; then echo "   [teste] $*"; else "$@"; fi
}

[ -f "$GUARDA/quando" ] || { echo "Nada para desfazer: a migração não rodou ($GUARDA/quando)." >&2; exit 1; }

echo ":: Parando o Eclipse"
sis qs -c eclipse kill >/dev/null 2>&1 || true
sis systemctl --user disable --now eclipse-hooks.path eclipse-rgb.service 2>/dev/null || true

echo ":: Pacote antigo"
pacote="$(compgen -G "$GUARDA/pacote/*.pkg.tar.zst" | head -1 || true)"
if [ -n "$pacote" ]; then
    sis sudo pacman -U --noconfirm "$pacote"
else
    echo "   sem pacote de volta guardado: instale midnight-shell-git e midnight-cli-git pelo AUR"
fi

echo ":: Pastas"
if [ -f "$GUARDA/pastas.txt" ]; then
    tac "$GUARDA/pastas.txt" | while read -r de para; do
        if [ -L "$HOME/$de" ] && [ -d "$HOME/$para" ]; then
            rm "$HOME/$de"
            mv "$HOME/$para" "$HOME/$de"
            echo "   ~/$para → ~/$de"
        fi
    done
fi

echo ":: Arquivos editados (Hyprland, esquema de cores, estado dos dots)"
if [ -d "$GUARDA/copia" ]; then
    # as cópias foram feitas com os caminhos novos (eclipse); voltam para os antigos
    (cd "$GUARDA/copia" && find . -type f -o -type l) | while read -r rel; do
        rel="${rel#./}"
        destino="$rel"
        case "$rel" in
            .config/eclipse/*) destino=".config/caelestia/${rel#.config/eclipse/}" ;;
            .local/state/eclipse/*) destino=".local/state/caelestia/${rel#.local/state/eclipse/}" ;;
        esac
        mkdir -p "$(dirname "$HOME/$destino")"
        cp -a "$GUARDA/copia/$rel" "$HOME/$destino"
    done
fi

echo ":: Arquivos que tinham saído do lugar"
if [ -f "$GUARDA/guardados.txt" ]; then
    while read -r rel; do
        [ -e "$GUARDA/home/$rel" ] || [ -L "$GUARDA/home/$rel" ] || continue
        if [ -e "$HOME/$rel" ] || [ -L "$HOME/$rel" ]; then
            rm -rf "${HOME:?}/${rel:?}"
        fi
        mkdir -p "$(dirname "$HOME/$rel")"
        mv "$GUARDA/home/$rel" "$HOME/$rel"
    done < "$GUARDA/guardados.txt"
fi
# o eclipse-repaint.fish duplicaria o caelestia-repaint.fish
rm -f "$HOME/.config/fish/conf.d/eclipse-repaint.fish"
[ -L "$HOME/.config/quickshell/eclipse" ] && rm "$HOME/.config/quickshell/eclipse"

echo ":: Serviços e shell"
sis systemctl --user daemon-reload
sis systemctl --user enable --now caelestia-hooks.path caelestia-rgb.service 2>/dev/null || true
sis hyprctl reload >/dev/null 2>&1 || true
sis setsid -f caelestia shell -d >/dev/null 2>&1 || true

mv "$GUARDA" "$GUARDA.desfeita-$(date +%Y%m%d-%H%M%S)"
echo "Pronto: de volta ao Caelestia."
