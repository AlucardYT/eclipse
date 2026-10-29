#!/usr/bin/env bash
# venv com OpenCV para a posição automática do relógio
set -e
venv="$HOME/.local/state/quickshell/.venv"
[ -x "$venv/bin/python" ] || python3 -m venv "$venv"
"$venv/bin/pip" install -q numpy opencv-python-headless
# o end-4 separado das instalações antigas duplica o relógio (o código agora vem no shell)
qs -c end4 kill >/dev/null 2>&1 || true
