#!/usr/bin/env bash
# Para quem mantém o Eclipse: traz os arquivos dos plugins da home, atualiza a branch dos
# dots, commita o que mudou e manda pro GitHub (se o repo tiver remoto).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
python3 -B ferramentas/puxar-da-home.py
ferramentas/publicar-dots.sh >/dev/null
git add -A
if ! git diff --cached --quiet; then
    mudou=$(git diff --cached --name-only | cut -d/ -f1-2 | sort -u | tr '\n' ' ')
    git commit -q -m "Atualização $(date '+%Y-%m-%d %H:%M'): ${mudou% }"
    echo "commit: $(git log --oneline -1)"
fi
if git remote | grep -q .; then
    git push -q origin main eclipse-dots
    echo "enviado"
else
    echo "sem remoto: só commit local (git remote add origin …)"
fi
