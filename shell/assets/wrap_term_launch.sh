#!/usr/bin/env sh

cat ~/.local/state/eclipse/sequences.txt 2>/dev/null

exec "$@"
