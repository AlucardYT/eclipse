#!/bin/bash
# Refaz o port dos widgets do ii (código em ~/Projetos/ii-p3drovfx): copia os widgets e a
# camada de compatibilidade, regenera Config/Appearance/catálogo e compila tudo.
set -e
cd "$(dirname "$0")"
python3 portar-widgets.py
python3 gerar-config-ii.py
python3 gerar-appearance-ii.py
python3 gerar-catalogo-widgets.py
../testar-qml.sh | tail -1
