#!/usr/bin/env bash
# Instala o Eclipse: baixa o repo (privado: precisa do convite e do gh auth login)
# e abre o instalador gráfico. Rodar de dentro do repo usa ele mesmo.
set -e
echo ":: Pacotes do instalador"
sudo pacman -S --needed --noconfirm git github-cli python-gobject libadwaita foot

repo="$HOME/Projetos/eclipse"
aqui="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$aqui" ] && [ -f "$aqui/instalador/eclipse_central/__init__.py" ]; then
    repo="$aqui"
elif [ ! -d "$repo/.git" ]; then
    gh auth status >/dev/null 2>&1 || gh auth login
    mkdir -p "$(dirname "$repo")"
    gh repo clone AlucardYT/eclipse "$repo"
fi
PYTHONPATH="$repo/instalador" exec python3 -m eclipse_central
