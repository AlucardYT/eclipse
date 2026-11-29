#!/bin/bash
set -e
cd "$(dirname "$0")"
python3 port-widgets.py
python3 gen-config-ii.py
python3 gen-appearance-ii.py
python3 gen-widget-catalog.py
../test-qml.sh | tail -1
