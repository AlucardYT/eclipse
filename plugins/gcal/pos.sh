#!/usr/bin/env bash
f="$HOME/.config/eclipse/google-calendar.json"
[ -e "$f" ] && exit 0
mkdir -p "$(dirname "$f")"
printf '{\n    "calendars": []\n}\n' > "$f"
echo "coloque as URLs iCal (endereço secreto) em $f"
