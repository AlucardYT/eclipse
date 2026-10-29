#!/usr/bin/env bash
# Atualiza a branch "eclipse-dots" (só a pasta dots/, na raiz) a partir da main.
# É dela que `eclipse install` / `eclipse update` copiam a config do Hyprland, fish etc.
set -euo pipefail
cd "$(dirname "$0")/.."
git subtree split --quiet --prefix=dots -b eclipse-dots main >/dev/null
git rev-parse --short eclipse-dots
