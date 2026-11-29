#!/usr/bin/env bash
site="$(python3 -m site --user-site)"
rm -f "$site/caelestia_tweaks.py" "$site/caelestia_tweaks.pth"
find "$HOME/.cache/eclipse/schemes" -name '*.json' ! -name '*score*' -delete 2>/dev/null || true
