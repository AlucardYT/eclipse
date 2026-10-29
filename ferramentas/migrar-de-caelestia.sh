#!/usr/bin/env bash
# Traz uma instalação do Caelestia (caelestia-shell + caelestia-alucard + midnight-*) para
# o Eclipse. Quem chama é o instalador (python3 -m eclipse_central instalar), em dois passos:
#
#   migrar-de-caelestia.sh --preparar   antes de trocar os pacotes: compila o pacote de volta
#                                       (mesmos arquivos do midnight) para o voltar-para-caelestia.sh
#   migrar-de-caelestia.sh              depois do eclipse-git instalado: move pastas, ajusta
#                                       Hyprland, serviços, esquema de cores e senhas
#
# Tudo que é tirado do lugar fica em ~/.local/share/eclipse-migracao/ (o voltar usa).
# ECLIPSE_MIGRAR_TESTE=1 só mostra os comandos de sistema (systemctl, qs, hyprctl, pacman…).
set -euo pipefail

REPO="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
GUARDA="$HOME/.local/share/eclipse-migracao"
PACOTE_VOLTA_COMMIT=b2a4803  # fase 1: Eclipse ainda com os nomes do Caelestia/midnight
TESTE="${ECLIPSE_MIGRAR_TESTE:-0}"

sis() { # comando de sistema (pula no modo teste)
    if [ "$TESTE" = 1 ]; then echo "   [teste] $*"; else "$@"; fi
}

guardar() { # move ~/<rel> para a guarda (mantendo o caminho)
    local rel="$1"
    [ -e "$HOME/$rel" ] || [ -L "$HOME/$rel" ] || return 0
    mkdir -p "$GUARDA/home/$(dirname "$rel")"
    mv "$HOME/$rel" "$GUARDA/home/$rel"
    echo "$rel" >> "$GUARDA/guardados.txt"
}

copiar_guarda() { # cópia (o original continua no lugar, para ser editado)
    local rel="$1"
    [ -e "$HOME/$rel" ] || return 0
    mkdir -p "$GUARDA/copia/$(dirname "$rel")"
    cp -a "$HOME/$rel" "$GUARDA/copia/$rel"
}

preparar() {
    local destino="$GUARDA/pacote"
    if compgen -G "$destino/*.pkg.tar.zst" >/dev/null; then
        echo "   pacote de volta já existe"
        return 0
    fi
    mkdir -p "$destino"
    echo "   compilando (leva alguns minutos, sem mostrar nada; acompanhe com: tail -f $GUARDA/pacote.log)"
    local arvore
    arvore="$(mktemp -d "$GUARDA/arvore.XXXXXX")"
    git -C "$REPO" archive "$PACOTE_VOLTA_COMMIT" | tar -x -C "$arvore"
    git -C "$REPO" rev-parse --short "$PACOTE_VOLTA_COMMIT" > "$arvore/.revisao"
    # o PKGBUILD da fase 1 lê a revisão do git: sem .git, troca pela gravada
    sed -i "s|git -C \"\$_raiz\" rev-list --count HEAD|echo 102|; s|git -C \"\$_raiz\" rev-parse --short=7 HEAD|cat \"\$_raiz/.revisao\"|; s|git -C \"\$_raiz\" rev-parse --short HEAD|cat \"\$_raiz/.revisao\"|" "$arvore/pkg/PKGBUILD"
    (cd "$arvore/pkg" && PKGDEST="$destino" makepkg -f --noconfirm > "$GUARDA/pacote.log" 2>&1) || { echo "   falhou: veja $GUARDA/pacote.log"; rm -rf "${arvore:?}"; return 1; }
    rm -rf "$arvore"
    echo "   pacote de volta em $destino"
}

mover_pasta() { # ~/<de> → ~/<para>, com symlink no lugar antigo
    local de="$1" para="$2"
    [ -d "$HOME/$de" ] && [ ! -L "$HOME/$de" ] || return 0
    if [ -e "$HOME/$para" ]; then
        echo "   $para já existe: $de fica onde está"
        return 0
    fi
    mkdir -p "$(dirname "$HOME/$para")"
    mv "$HOME/$de" "$HOME/$para"
    ln -s "$(basename "$para")" "$HOME/$de"
    echo "$de $para" >> "$GUARDA/pastas.txt"
    echo "   ~/$de → ~/$para"
}

# Só os padrões que mudaram de nome; o resto (caelestia como tema de app etc.) fica
SED_HYPR=(
    -e 's/global\("caelestia:/global("eclipse:/g'
    -e 's/qs -c caelestia/qs -c eclipse/g'
    -e 's/namespace = "caelestia-/namespace = "eclipse-/g'
    -e 's#(\.config|config_dir \.\. ")/caelestia/#\1/eclipse/#g'
    -e 's#/\.config/caelestia/#/.config/eclipse/#g'
    -e 's/(^|[^-[:alnum:]_])caelestia (shell|screenshot|record|clipboard|emoji|wallpaper|scheme|toggle|resizer|search|install|update)\b/\1eclipse \2/g'
)

migrar() {
    mkdir -p "$GUARDA"
    date +%s > "$GUARDA/quando"

    echo "   parando o shell antigo e os serviços dele"
    sis qs -c caelestia kill >/dev/null 2>&1 || true
    sis systemctl --user disable --now caelestia-hooks.path caelestia-rgb.service 2>/dev/null || true

    echo "   pastas"
    mover_pasta .config/caelestia .config/eclipse
    mover_pasta .local/state/caelestia .local/state/eclipse
    mover_pasta .cache/caelestia .cache/eclipse
    mover_pasta .local/share/caelestia .local/share/eclipse
    mover_pasta .config/caelestia-rgb .config/eclipse-rgb
    mover_pasta .local/share/caelestia-rgb .local/share/eclipse-rgb

    echo "   shell antigo e arquivos que os plugins do Eclipse substituem"
    guardar .config/quickshell/caelestia
    for rel in .local/bin/caelestia-hooks .local/bin/caelestia-rgb .local/bin/caelestia-sync \
               .local/bin/caelestia-we-capas .local/bin/caelestia-update .local/bin/caelestia-enviar \
               .local/share/applications/caelestia-nexus.desktop .local/share/applications/caelestia-update.desktop \
               .local/share/caelestia-update \
               .config/systemd/user/caelestia-hooks.path .config/systemd/user/caelestia-hooks.service \
               .config/systemd/user/caelestia-rgb.service .config/fish/conf.d/caelestia-repaint.fish; do
        guardar "$rel"
    done
    local site
    site="$(python3 -m site --user-site)"
    for f in caelestia_tweaks.py caelestia_tweaks.pth; do
        [ -e "$site/$f" ] && guardar "${site#"$HOME"/}/$f"
    done

    echo "   Hyprland"
    local f
    while IFS= read -r -d '' f; do
        grep -q caelestia "$f" || continue
        copiar_guarda "${f#"$HOME"/}"
        sed -E -i "${SED_HYPR[@]}" "$f"
    done < <(find "$HOME/.config/hypr" "$HOME/.config/eclipse" -maxdepth 3 -name '*.lua' -type f -print0 2>/dev/null)

    echo "   controle do Xbox (atalhos globais do shell)"
    local xbox="$HOME/.config/controle-xbox/config.json"
    if [ -f "$xbox" ] && grep -q '"caelestia:' "$xbox"; then
        copiar_guarda .config/controle-xbox/config.json
        sed -i 's/"caelestia:/"eclipse:/g' "$xbox"
        sis systemctl --user try-restart controle-xbox.service 2>/dev/null || true
    fi

    echo "   esquema de cores"
    local scheme="$HOME/.local/state/eclipse/scheme.json"
    if [ -f "$scheme" ] && grep -q '"name": *"caelestia"' "$scheme"; then
        copiar_guarda .local/state/eclipse/scheme.json
        sed -i 's/"name": *"caelestia"/"name": "eclipse"/' "$scheme"
    fi

    echo "   dots (Hyprland, fish… agora vêm do repo do Eclipse)"
    if [ -d "$HOME/.local/state/eclipse/dots" ]; then
        guardar .local/state/eclipse/dots
    fi
    local estado="$HOME/.local/state/eclipse/dots-state.json" ponta
    ponta="$(git -C "$REPO" rev-parse --verify -q eclipse-dots || true)"
    if [ -f "$estado" ] && [ -n "$ponta" ]; then
        copiar_guarda .local/state/eclipse/dots-state.json
        python3 - "$estado" "$ponta" <<'PY'
import json, sys
caminho, ponta = sys.argv[1:]
d = json.load(open(caminho))
d["applied_rev"] = ponta
json.dump(d, open(caminho, "w"))
PY
    fi

    echo "   senhas guardadas (GitHub, SteamGridDB)"
    if command -v secret-tool >/dev/null; then
        local conta valor
        for conta in github steamgriddb; do
            valor="$(secret-tool lookup service caelestia-shell account "$conta" 2>/dev/null || true)"
            if [ -n "$valor" ] && [ "$TESTE" != 1 ]; then
                printf '%s' "$valor" | secret-tool store --label="Eclipse $conta" service eclipse-shell account "$conta"
            fi
        done
    fi

    echo "   pronto: o que saiu do lugar está em $GUARDA"
}

case "${1:-}" in
    --preparar) preparar ;;
    "") migrar ;;
    *) echo "uso: $0 [--preparar]" >&2; exit 2 ;;
esac
