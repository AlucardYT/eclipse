#!/usr/bin/env bash
# Os ajustes de cor agora vêm na própria CLI: tira o .pth antigo e limpa o cache de esquemas
site="$(python3 -m site --user-site)"
rm -f "$site/caelestia_tweaks.py" "$site/caelestia_tweaks.pth"
find "$HOME/.cache/eclipse/schemes" -name '*.json' ! -name '*score*' -delete 2>/dev/null || true
