#!/usr/bin/env bash
set -e
venv="$HOME/.local/state/quickshell/.venv"
[ -x "$venv/bin/python" ] || python3 -m venv "$venv"
"$venv/bin/pip" install -q numpy opencv-python-headless
qs -c end4 kill >/dev/null 2>&1 || true
