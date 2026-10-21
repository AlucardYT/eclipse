#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Fallback: o end4 às vezes é reiniciado sem essa variável (qs -c end4 -d puro)
: "${ILLOGICAL_IMPULSE_VIRTUAL_ENV:=$HOME/.local/state/quickshell/.venv}"
source $(eval echo $ILLOGICAL_IMPULSE_VIRTUAL_ENV)/bin/activate
"$SCRIPT_DIR/least_busy_region.py" "$@"
deactivate
