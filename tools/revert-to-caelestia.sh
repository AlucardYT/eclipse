#!/usr/bin/env bash
set -euo pipefail

STASH="$HOME/.local/share/eclipse-migracao"
DRY_RUN="${ECLIPSE_MIGRAR_TESTE:-0}"

run() {
    if [ "$DRY_RUN" = 1 ]; then echo "   [dry run] $*"; else "$@"; fi
}

[ -f "$STASH/quando" ] || { echo "Nothing to undo: the migration never ran ($STASH/quando)." >&2; exit 1; }

echo ":: Stopping Eclipse"
run qs -c eclipse kill >/dev/null 2>&1 || true
run systemctl --user disable --now eclipse-hooks.path eclipse-rgb.service 2>/dev/null || true

echo ":: Old package"
package="$(compgen -G "$STASH/pacote/*.pkg.tar.zst" | head -1 || true)"
if [ -n "$package" ]; then
    run sudo pacman -U --noconfirm "$package"
else
    echo "   no saved revert package: install midnight-shell-git and midnight-cli-git from the AUR"
fi

echo ":: Folders"
if [ -f "$STASH/pastas.txt" ]; then
    tac "$STASH/pastas.txt" | while read -r from to; do
        if [ -L "$HOME/$from" ] && [ -d "$HOME/$to" ]; then
            rm "$HOME/$from"
            mv "$HOME/$to" "$HOME/$from"
            echo "   ~/$to → ~/$from"
        fi
    done
fi

echo ":: Edited files (Hyprland, colour scheme, dots state)"
if [ -d "$STASH/copia" ]; then
    (cd "$STASH/copia" && find . -type f -o -type l) | while read -r rel; do
        rel="${rel#./}"
        dest="$rel"
        case "$rel" in
            .config/eclipse/*) dest=".config/caelestia/${rel#.config/eclipse/}" ;;
            .local/state/eclipse/*) dest=".local/state/caelestia/${rel#.local/state/eclipse/}" ;;
        esac
        mkdir -p "$(dirname "$HOME/$dest")"
        cp -a "$STASH/copia/$rel" "$HOME/$dest"
    done
fi

echo ":: Files that were moved aside"
if [ -f "$STASH/guardados.txt" ]; then
    while read -r rel; do
        [ -e "$STASH/home/$rel" ] || [ -L "$STASH/home/$rel" ] || continue
        if [ -e "$HOME/$rel" ] || [ -L "$HOME/$rel" ]; then
            rm -rf "${HOME:?}/${rel:?}"
        fi
        mkdir -p "$(dirname "$HOME/$rel")"
        mv "$STASH/home/$rel" "$HOME/$rel"
    done < "$STASH/guardados.txt"
fi
rm -f "$HOME/.config/fish/conf.d/eclipse-repaint.fish"
[ -L "$HOME/.config/quickshell/eclipse" ] && rm "$HOME/.config/quickshell/eclipse"

echo ":: Services and shell"
run systemctl --user daemon-reload
run systemctl --user enable --now caelestia-hooks.path caelestia-rgb.service 2>/dev/null || true
run hyprctl reload >/dev/null 2>&1 || true
run setsid -f caelestia shell -d >/dev/null 2>&1 || true

mv "$STASH" "$STASH.undone-$(date +%Y%m%d-%H%M%S)"
echo "Done: back on Caelestia."
