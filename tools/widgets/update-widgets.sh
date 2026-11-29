#!/bin/bash
set -e
cd "$(dirname "$0")"
python3 portar-widgets.py
python3 gerar-config-ii.py
python3 gerar-appearance-ii.py
python3 gerar-catalogo-widgets.py
../testar-qml.sh | tail -1
