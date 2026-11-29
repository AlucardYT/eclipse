#!/bin/bash
repo=() aur=()
for p in "$@"; do
  pacman -Q "$p" &>/dev/null && continue
  if pacman -Si "$p" &>/dev/null; then repo+=("$p"); else aur+=("$p"); fi
done
[ ${#repo[@]} -eq 0 ] && [ ${#aur[@]} -eq 0 ] && { echo "No missing packages."; exit 0; }
if [ ${#repo[@]} -gt 0 ]; then
  echo ":: Installing: ${repo[*]}"
  sudo pacman -S --needed --noconfirm "${repo[@]}" || exit 1
fi
if [ ${#aur[@]} -gt 0 ]; then
  helper="$(command -v paru || command -v yay)"
  if [ -z "$helper" ]; then
    echo "No paru or yay to install from the AUR: ${aur[*]}"
    exit 1
  fi
  echo ":: Installing from the AUR: ${aur[*]}"
  "$helper" -S --needed --noconfirm "${aur[@]}" || exit 1
fi
