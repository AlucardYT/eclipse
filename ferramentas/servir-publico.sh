#!/usr/bin/env bash
# Finge que o repo é público para testar a instalação numa VM (QEMU com -nic user).
# Serve uma cópia dos commits deste repo (main + eclipse-dots; mudanças não commitadas
# ficam de fora, como no GitHub) e o instalar.sh em http://10.0.2.2:PORTA, que é como
# a VM enxerga este PC. Só escuta no 127.0.0.1: nada fica aberto para a rede.
#
# Na VM:
#   curl -fsSL http://10.0.2.2:8000/instalar.sh | ECLIPSE_REPO=http://10.0.2.2:8000/eclipse.git bash
set -euo pipefail
porta="${1:-8000}"
repo="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
dir="$(mktemp -d -t eclipse-publico.XXXXXX)"
trap 'rm -rf "$dir"' EXIT

git clone -q --bare "$repo" "$dir/eclipse.git"
git -C "$dir/eclipse.git" update-server-info
git -C "$repo" show main:instalar.sh > "$dir/instalar.sh"

echo ":: main $(git -C "$dir/eclipse.git" rev-parse --short main)," \
     "eclipse-dots $(git -C "$dir/eclipse.git" rev-parse --short eclipse-dots 2>/dev/null || echo FALTANDO)"
echo ":: Na VM:"
echo "   curl -fsSL http://10.0.2.2:$porta/instalar.sh | ECLIPSE_REPO=http://10.0.2.2:$porta/eclipse.git bash"
echo ":: Ctrl+C para parar"
cd "$dir"
python3 -m http.server "$porta" --bind 127.0.0.1
