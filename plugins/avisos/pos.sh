#!/bin/sh
systemctl --user daemon-reload 2>/dev/null || true
if grep -q '"papel": "recebe"' "$HOME/.config/eclipse/avisos.json" 2>/dev/null; then
    systemctl --user enable --now eclipse-avisos.service 2>/dev/null || true
    systemctl --user restart eclipse-avisos.service 2>/dev/null || true
fi
