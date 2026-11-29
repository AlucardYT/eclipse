#!/usr/bin/env bash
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
