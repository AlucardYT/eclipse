#!/usr/bin/env bash
set -e
echo ":: Pacotes do instalador"
sudo pacman -S --needed --noconfirm git github-cli python-gobject libadwaita foot

repo="$HOME/Projetos/eclipse"
aqui="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$aqui" ] && [ -f "$aqui/instalador/eclipse_central/__init__.py" ]; then
    repo="$aqui"
elif [ ! -d "$repo/.git" ]; then
    mkdir -p "$(dirname "$repo")"
    echo ":: Baixando o Eclipse"
    if ! GIT_TERMINAL_PROMPT=0 git clone "${ECLIPSE_REPO:-https://github.com/AlucardYT/eclipse.git}" "$repo"; then
        echo ":: Repo não está público: entrando pelo gh"
        gh auth status >/dev/null 2>&1 || gh auth login
        gh repo clone AlucardYT/eclipse "$repo"
    fi
    git -C "$repo" branch -q eclipse-dots origin/eclipse-dots 2>/dev/null || true
fi
PYTHONPATH="$repo/instalador" exec python3 -m eclipse_central
