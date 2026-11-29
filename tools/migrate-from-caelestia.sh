#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
STASH="$HOME/.local/share/eclipse-migracao"
REVERT_PACKAGE_COMMIT=b2a4803
DRY_RUN="${ECLIPSE_MIGRAR_TESTE:-0}"

run() {
    if [ "$DRY_RUN" = 1 ]; then echo "   [dry run] $*"; else "$@"; fi
}

stash() {
    local rel="$1"
    [ -e "$HOME/$rel" ] || [ -L "$HOME/$rel" ] || return 0
    mkdir -p "$STASH/home/$(dirname "$rel")"
    mv "$HOME/$rel" "$STASH/home/$rel"
    echo "$rel" >> "$STASH/guardados.txt"
}

stash_copy() {
    local rel="$1"
    [ -e "$HOME/$rel" ] || return 0
    mkdir -p "$STASH/copia/$(dirname "$rel")"
    cp -a "$HOME/$rel" "$STASH/copia/$rel"
}

prepare() {
    local dest="$STASH/pacote"
    if compgen -G "$dest/*.pkg.tar.zst" >/dev/null; then
        echo "   revert package already exists"
        return 0
    fi
    mkdir -p "$dest"
    echo "   building (takes a few minutes)"
    local tree
    tree="$(mktemp -d "$STASH/tree.XXXXXX")"
    git -C "$REPO" archive "$REVERT_PACKAGE_COMMIT" | tar -x -C "$tree"
    git -C "$REPO" rev-parse --short "$REVERT_PACKAGE_COMMIT" > "$tree/.revision"
    sed -i "s|git -C \"\$_raiz\" rev-list --count HEAD|echo 102|; s|git -C \"\$_raiz\" rev-parse --short=7 HEAD|cat \"\$_raiz/.revision\"|; s|git -C \"\$_raiz\" rev-parse --short HEAD|cat \"\$_raiz/.revision\"|" "$tree/pkg/PKGBUILD"
    (cd "$tree/pkg" && PKGDEST="$dest" makepkg -f --noconfirm 2>&1 | tee "$STASH/pacote.log"; exit "${PIPESTATUS[0]}") || { echo "   failed: see $STASH/pacote.log"; rm -rf "${tree:?}"; return 1; }
    rm -rf "$tree"
    echo "   revert package in $dest"
}

move_dir() {
    local from="$1" to="$2"
    [ -d "$HOME/$from" ] && [ ! -L "$HOME/$from" ] || return 0
    if [ -e "$HOME/$to" ]; then
        echo "   $to already exists: leaving $from where it is"
        return 0
    fi
    mkdir -p "$(dirname "$HOME/$to")"
    mv "$HOME/$from" "$HOME/$to"
    ln -s "$(basename "$to")" "$HOME/$from"
    echo "$from $to" >> "$STASH/pastas.txt"
    echo "   ~/$from → ~/$to"
}

SED_HYPR=(
    -e 's/global\("caelestia:/global("eclipse:/g'
    -e 's/qs -c caelestia/qs -c eclipse/g'
    -e 's/namespace = "caelestia-/namespace = "eclipse-/g'
    -e 's#(\.config|config_dir \.\. ")/caelestia/#\1/eclipse/#g'
    -e 's#/\.config/caelestia/#/.config/eclipse/#g'
    -e 's/(^|[^-[:alnum:]_])caelestia (shell|screenshot|record|clipboard|emoji|wallpaper|scheme|toggle|resizer|search|install|update)\b/\1eclipse \2/g'
)

migrate() {
    mkdir -p "$STASH"
    date +%s > "$STASH/quando"

    echo "   stopping the old shell and its services"
    run qs -c caelestia kill >/dev/null 2>&1 || true
    run systemctl --user disable --now caelestia-hooks.path caelestia-rgb.service 2>/dev/null || true

    echo "   folders"
    move_dir .config/caelestia .config/eclipse
    move_dir .local/state/caelestia .local/state/eclipse
    move_dir .cache/caelestia .cache/eclipse
    move_dir .local/share/caelestia .local/share/eclipse
    move_dir .config/caelestia-rgb .config/eclipse-rgb
    move_dir .local/share/caelestia-rgb .local/share/eclipse-rgb

    echo "   old shell and files the Eclipse plugins replace"
    stash .config/quickshell/caelestia
    for rel in .local/bin/caelestia-hooks .local/bin/caelestia-rgb .local/bin/caelestia-sync \
               .local/bin/caelestia-we-capas .local/bin/caelestia-update .local/bin/caelestia-enviar \
               .local/share/applications/caelestia-nexus.desktop .local/share/applications/caelestia-update.desktop \
               .local/share/caelestia-update \
               .config/systemd/user/caelestia-hooks.path .config/systemd/user/caelestia-hooks.service \
               .config/systemd/user/caelestia-rgb.service .config/fish/conf.d/caelestia-repaint.fish; do
        stash "$rel"
    done
    local site
    site="$(python3 -m site --user-site)"
    for f in caelestia_tweaks.py caelestia_tweaks.pth; do
        [ -e "$site/$f" ] && stash "${site#"$HOME"/}/$f"
    done

    echo "   Hyprland"
    local f
    while IFS= read -r -d '' f; do
        grep -q caelestia "$f" || continue
        stash_copy "${f#"$HOME"/}"
        sed -E -i "${SED_HYPR[@]}" "$f"
    done < <(find "$HOME/.config/hypr" "$HOME/.config/eclipse" -maxdepth 3 -name '*.lua' -type f -print0 2>/dev/null)

    echo "   Xbox controller (shell global shortcuts)"
    local xbox="$HOME/.config/controle-xbox/config.json"
    if [ -f "$xbox" ] && grep -q '"caelestia:' "$xbox"; then
        stash_copy .config/controle-xbox/config.json
        sed -i 's/"caelestia:/"eclipse:/g' "$xbox"
        run systemctl --user try-restart controle-xbox.service 2>/dev/null || true
    fi

    echo "   colour scheme"
    local scheme="$HOME/.local/state/eclipse/scheme.json"
    if [ -f "$scheme" ] && grep -q '"name": *"caelestia"' "$scheme"; then
        stash_copy .local/state/eclipse/scheme.json
        sed -i 's/"name": *"caelestia"/"name": "eclipse"/' "$scheme"
    fi

    echo "   dots (Hyprland, fish… now come from the Eclipse repo)"
    if [ -d "$HOME/.local/state/eclipse/dots" ]; then
        stash .local/state/eclipse/dots
    fi
    local state="$HOME/.local/state/eclipse/dots-state.json" tip
    tip="$(git -C "$REPO" rev-parse --verify -q eclipse-dots || true)"
    if [ -f "$state" ] && [ -n "$tip" ]; then
        stash_copy .local/state/eclipse/dots-state.json
        python3 - "$state" "$tip" <<'PY'
import json, sys
path, tip = sys.argv[1:]
d = json.load(open(path))
d["applied_rev"] = tip
json.dump(d, open(path, "w"))
PY
    fi

    echo "   saved passwords (GitHub, SteamGridDB)"
    if command -v secret-tool >/dev/null; then
        local account value
        for account in github steamgriddb; do
            value="$(secret-tool lookup service caelestia-shell account "$account" 2>/dev/null || true)"
            if [ -n "$value" ] && [ "$DRY_RUN" != 1 ]; then
                printf '%s' "$value" | secret-tool store --label="Eclipse $account" service eclipse-shell account "$account"
            fi
        done
    fi

    echo "   done: everything moved aside is in $STASH"
}

case "${1:-}" in
    --prepare|--preparar) prepare ;;
    "") migrate ;;
    *) echo "usage: $0 [--prepare]" >&2; exit 2 ;;
esac
