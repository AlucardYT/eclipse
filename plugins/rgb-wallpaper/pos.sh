#!/usr/bin/env bash
set -e
venv="$HOME/.local/share/eclipse-rgb/venv"
[ -x "$venv/bin/python" ] || python3 -m venv "$venv"
"$venv/bin/pip" install -q openrgb-python
