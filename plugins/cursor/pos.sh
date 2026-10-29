#!/usr/bin/env bash
gsettings set org.gnome.desktop.interface cursor-theme W11-Dynamic
[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && hyprctl setcursor W11-Dynamic 24 >/dev/null
exit 0
