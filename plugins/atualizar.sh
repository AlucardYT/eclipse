#!/bin/bash
# Copia as mods do sistema para este repo (modulos/<id>/), faz commit e push.
# Também faz commit + push do shell (~/.config/quickshell/caelestia).
# --sem-git = só copia.
# Depois envia os outros projetos do ~/Projetos e garante o acesso dos colaboradores.
set -e
# Só no PC do Alucard: em quem instalou, isto misturaria a home da pessoa no repo
if [ ! -f "$HOME/.config/caelestia-update/dono" ]; then
  echo "Isto só roda no PC do Alucard (manda as mods dele pro GitHub). Pra atualizar, use o Caelestia Update."
  exit 1
fi
REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$REPO/modulos.sh"
cd "$HOME"

EXCLUDES=(--exclude '*.log' --exclude 'logs/' --exclude '*.bak*' --exclude '__pycache__' --exclude '.venv')

for id in "${MODULOS[@]}"; do
  dst="$REPO/modulos/$id"
  rm -rf "$dst/home" "$dst/etc"
  for p in ${MOD_HOME[$id]}; do
    [ -e "$p" ] || { echo "pulando (não existe): ~/$p"; continue; }
    mkdir -p "$dst/home/$(dirname "$p")"
    if [ -d "$p" ]; then
      rsync -a "${EXCLUDES[@]}" "$p/" "$dst/home/$p/"
    else
      cp -a "$p" "$dst/home/$p"
    fi
  done
  for f in ${MOD_ETC[$id]}; do
    [ -r "/etc/$f" ] || continue
    mkdir -p "$dst/etc/$(dirname "$f")"
    cp "/etc/$f" "$dst/etc/$f"
  done
  # A home vira @HOME@ nos arquivos de texto; o install.sh troca pela home de quem instala
  [ -d "$dst/home" ] && grep -rlIF -- "$HOME" "$dst/home" | while read -r f; do
    sed -i "s|$HOME|@HOME@|g" "$f"
  done
done

# Ajuste do gerador de cores (fica no site-packages do usuário)
SITE="$(python3 -m site --user-site)"
mkdir -p "$REPO/modulos/cores/python"
cp "$SITE/caelestia_tweaks.py" "$SITE/caelestia_tweaks.pth" "$REPO/modulos/cores/python/"

[ "$1" = "--sem-git" ] && exit 0

# Shell
SHELL_DIR="$HOME/.config/quickshell/caelestia"
if [ -d "$SHELL_DIR/.git" ]; then
  cd "$SHELL_DIR"
  git add -A
  # Título diz o que mudou (aparece pros amigos no Caelestia Update)
  partes=$(git diff --cached --name-only | awk -F/ '{print ($1=="modules" && NF>2) ? $2 : $1}' | sort -u | head -8 | paste -sd, | sed 's/,/, /g')
  git diff --cached --quiet || git commit -qm "Atualização $(date '+%Y-%m-%d %H:%M'): $partes"
  git push -q origin main upstream && echo "caelestia-shell enviado."
fi

cd "$REPO"
git add -A
if ! git diff --cached --quiet; then
  mods=$(git diff --cached --name-only | sed -n 's|^modulos/\([^/]*\)/.*|\1|p; t; s|^\([^/]*\).*|\1|p' | sort -u | paste -sd, | sed 's/,/, /g')
  git commit -qm "Atualização $(date '+%Y-%m-%d %H:%M'): $mods"
fi
# Envia também commits feitos antes (ex.: correções no install.sh) mesmo sem mudança nova
if [ -n "$(git log --oneline @{u}..HEAD 2>/dev/null)" ]; then
  git push -q && echo "caelestia-alucard enviado pro GitHub."
else
  echo "caelestia-alucard: nada mudou."
fi

# Outros projetos (aba Projetos do Caelestia Update): envia commits já feitos
for d in "$HOME"/Projetos/*/; do
  nome=$(basename "$d")
  case "$nome" in caelestia-alucard|dotfiles) continue ;; esac
  url=$(git -C "$d" remote get-url origin 2>/dev/null) || continue
  [[ $url == *github.com[:/]AlucardYT/* ]] || continue
  if [ -n "$(git -C "$d" log --oneline @{u}..HEAD 2>/dev/null)" ]; then
    git -C "$d" push -q && echo "$nome enviado." || echo "$nome: não deu pra enviar."
  fi
done

# Quem tem acesso a todos os repos privados (menos o dotfiles); repo novo entra sozinho
COLABORADORES=(Calil1)
if command -v gh >/dev/null; then
  for r in $(gh repo list AlucardYT --visibility private --limit 200 --json name --jq '.[].name'); do
    [ "$r" = dotfiles ] && continue
    for c in "${COLABORADORES[@]}"; do
      gh api "repos/AlucardYT/$r/collaborators/$c" --silent 2>/dev/null && continue
      gh api "repos/AlucardYT/$r/invitations" --jq '.[].invitee.login' 2>/dev/null | grep -qx "$c" && continue
      gh api -X PUT "repos/AlucardYT/$r/collaborators/$c" -f permission=push --silent &&
        echo "$c convidada para $r."
    done
  done
fi
