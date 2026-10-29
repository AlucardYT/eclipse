#!/bin/bash
# Instala os pacotes que faltam: oficiais pelo pacman, o resto pelo AUR (paru/yay).
# Uso: pacotes.sh pacote...   (roda num terminal, o sudo pede a senha)
oficiais=() aur=()
for p in "$@"; do
  pacman -Q "$p" &>/dev/null && continue
  if pacman -Si "$p" &>/dev/null; then oficiais+=("$p"); else aur+=("$p"); fi
done
[ ${#oficiais[@]} -eq 0 ] && [ ${#aur[@]} -eq 0 ] && { echo "Nenhum pacote faltando."; exit 0; }
if [ ${#oficiais[@]} -gt 0 ]; then
  echo ":: Instalando: ${oficiais[*]}"
  sudo pacman -S --needed --noconfirm "${oficiais[@]}" || exit 1
fi
if [ ${#aur[@]} -gt 0 ]; then
  h="$(command -v paru || command -v yay)"
  if [ -z "$h" ]; then
    echo "Sem paru/yay para instalar do AUR: ${aur[*]}"
    exit 1
  fi
  echo ":: Instalando do AUR: ${aur[*]}"
  "$h" -S --needed --noconfirm "${aur[@]}" || exit 1
fi
