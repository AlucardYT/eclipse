#!/bin/bash
# Instala as mods do caelestia-alucard por cima do Caelestia (midnight-shell).
# Sem argumentos abre um menu de caixas; veja --ajuda para rodar sem menu.
REPO="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$REPO/modulos.sh"
BACKUP="$HOME/.cache/caelestia-alucard/backup-$(date +%Y%m%d-%H%M%S)"

# ---------- Utilitários ----------
SIMULAR=0
declare -A SEL=()

existe() { [ -n "${MOD_DESC[$1]}" ]; }
marcado() { [ -n "${SEL[$1]}" ]; }
lista_csv() { tr ',' ' ' <<<"$1"; }

run() { # executa, ou só mostra no modo --simular
  if [ "$SIMULAR" = 1 ]; then
    local cmd="$*"
    [ ${#cmd} -gt 160 ] && cmd="${cmd:0:160}…"
    echo "   [simular] $cmd"
  else
    "$@"
  fi
}

# Guarda o que vai ser sobrescrito em ~/.cache/caelestia-alucard/backup-<data>/
guardar() {
  [ -e "$HOME/$1" ] || return 0
  run mkdir -p "$BACKUP/$(dirname "$1")"
  run cp -a "$HOME/$1" "$BACKUP/$1"
}

# Copia um caminho de modulos/<id>/home/ para a home e troca @HOME@ pela home
copiar_home() { # id caminho
  local src="$REPO/modulos/$1/home/$2" dst="$HOME/$2"
  [ -e "$src" ] || { echo "   (não está no repo: $2)"; return 0; }
  guardar "$2"
  run mkdir -p "$(dirname "$dst")"
  if [ -d "$src" ]; then
    run rsync -a "$src/" "$dst/"
  else
    run cp -a "$src" "$dst"
  fi
  [ "$SIMULAR" = 1 ] && return 0
  grep -rlIF '@HOME@' "$dst" 2>/dev/null | while read -r f; do
    sed -i "s|@HOME@|$HOME|g" "$f"
  done
}

instalar_etc() { # id caminho-relativo-a-etc
  local src="$REPO/modulos/$1/etc/$2"
  [ -f "$src" ] || { echo "   (não está no repo: etc/$2)"; return 0; }
  run sudo install -Dm644 "$src" "/etc/$2"
}

aur_helper() { command -v paru || command -v yay || true; }

# Instalação limpa do CachyOS/Arch pode vir sem paru/yay: instala o paru
# (pelo repo do CachyOS se tiver, senão compila o paru-bin do AUR)
garantir_aur_helper() {
  [ -n "$(aur_helper)" ] && return 0
  echo "   sem paru/yay: instalando o paru"
  if pacman -Si paru &>/dev/null; then
    run sudo pacman -S --needed --noconfirm paru
  else
    run sudo pacman -S --needed --noconfirm base-devel git || return 1
    local tmp; tmp="$(mktemp -d)"
    run git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin" &&
      (cd "$tmp/paru-bin" && run makepkg -si --noconfirm)
    rm -rf "$tmp"
  fi
  [ "$SIMULAR" = 1 ] || [ -n "$(aur_helper)" ]
}

instalar_pacotes() { # pacotes...
  local p oficiais=() aur=()
  for p in "$@"; do
    pacman -Q "$p" &>/dev/null && continue
    if pacman -Si "$p" &>/dev/null; then oficiais+=("$p"); else aur+=("$p"); fi
  done
  [ ${#oficiais[@]} -gt 0 ] && run sudo pacman -S --needed --noconfirm "${oficiais[@]}"
  if [ ${#aur[@]} -gt 0 ]; then
    garantir_aur_helper || { echo "   sem paru/yay para: ${aur[*]}"; return 1; }
    local h; h="$(aur_helper)"
    run "$h" -S --needed --noconfirm "${aur[@]}"
  fi
}

# ---------- Passos extras de cada módulo ----------
pos_shell() {
  local dst="$HOME/.config/quickshell/caelestia"
  if [ -d "$dst/.git" ]; then
    echo "   $dst já é um repo git — mantido (atualize com git pull)"
    return 0
  fi
  guardar ".config/quickshell/caelestia"
  [ -e "$dst" ] && run rm -rf "$dst"
  run mkdir -p "$(dirname "$dst")"
  if ! command -v git >/dev/null; then
    # Sem git: baixa a versão atual (sem histórico; o caelestia-sync precisa do git)
    run mkdir -p "$dst"
    if [ "$SIMULAR" = 1 ]; then
      echo "   [simular] curl …/caelestia-shell/archive/refs/heads/main.tar.gz | tar -xz -C $dst"
    else
      curl -fsSL https://github.com/AlucardYT/caelestia-shell/archive/refs/heads/main.tar.gz |
        tar -xz --strip-components=1 -C "$dst" || return 1
    fi
    return 0
  fi
  if command -v gh >/dev/null && gh auth status &>/dev/null; then
    run gh repo clone AlucardYT/caelestia-shell "$dst"
  else
    run git clone https://github.com/AlucardYT/caelestia-shell.git "$dst"
  fi
  run git -C "$dst" branch --track upstream origin/upstream 2>/dev/null || true
}

pos_end4() {
  local venv="$HOME/.local/state/quickshell/.venv"
  [ -x "$venv/bin/python" ] || run python3 -m venv "$venv"
  run "$venv/bin/pip" install -q numpy opencv-python-headless
}

pos_cores() {
  local site; site="$(python3 -m site --user-site)"
  run mkdir -p "$site"
  guardar "${site#"$HOME"/}/caelestia_tweaks.py"
  run cp "$REPO/modulos/cores/python/caelestia_tweaks.py" "$REPO/modulos/cores/python/caelestia_tweaks.pth" "$site/"
  # O cache de esquemas foi gerado sem o ajuste
  run find "$HOME/.cache/caelestia/schemes" -name '*.json' ! -name '*score*' -delete 2>/dev/null || true
}

pos_cursor() {
  run gsettings set org.gnome.desktop.interface cursor-theme W11-Dynamic
  [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && run hyprctl setcursor W11-Dynamic 24 >/dev/null
  return 0
}

pos_rgb_openrgb() {
  run sudo modprobe i2c-dev
}

pos_rgb_wallpaper() {
  local venv="$HOME/.local/share/caelestia-rgb/venv"
  [ -x "$venv/bin/python" ] || run python3 -m venv "$venv"
  run "$venv/bin/pip" install -q openrgb-python
}

pos_sddm() {
  local tema="/usr/share/sddm/themes/caelestia-espaco" f
  run sudo install -d "$tema"
  for f in Main.qml metadata.desktop theme.conf; do
    run sudo install -m644 "$REPO/modulos/sddm/tema/$f" "$tema/$f"
  done
  # cores, foto e fetch do tema
  local scheme="$HOME/.local/state/caelestia/scheme.json"
  [ -f "$scheme" ] && run "$HOME/.config/caelestia/hooks.d/sddm" "$scheme"
  run "$HOME/.local/bin/ligar-sddm"
}

# O config.fish do CachyOS faz source do cachyos-config.fish, que define fish_greeting = fastfetch
# depois do conf.d e esconde a saudação com o fetch animado; apaga a dele pra a nossa autocarregar
pos_terminal() {
  local cfg="$HOME/.config/fish/config.fish"
  grep -q 'cachyos-config.fish' "$cfg" 2>/dev/null || return 0
  grep -q 'functions -e fish_greeting' "$cfg" && return 0
  [ "$SIMULAR" = 1 ] && { echo "   [simular] desligaria a saudação do CachyOS em $cfg"; return 0; }
  guardar ".config/fish/config.fish"
  printf '\n# caelestia-alucard: usa a saudação do Caelestia (fetch animado) no lugar do fastfetch do CachyOS\nfunctions -e fish_greeting\n' >> "$cfg"
}

pos_gcal() {
  local f="$HOME/.config/caelestia/google-calendar.json"
  [ -e "$f" ] && return 0
  run mkdir -p "$(dirname "$f")"
  [ "$SIMULAR" = 1 ] || printf '{\n    "calendars": []\n}\n' > "$f"
  echo "   coloque as URLs iCal (endereço secreto) em $f"
}

instalar_modulo() { # id
  local id="$1" p
  [ -n "${MOD_PACOTES[$id]}" ] && { instalar_pacotes ${MOD_PACOTES[$id]} || return 1; }
  for p in ${MOD_HOME[$id]}; do copiar_home "$id" "$p"; done
  for p in ${MOD_ETC[$id]}; do instalar_etc "$id" "$p" || return 1; done
  local pos="pos_${id//-/_}"
  if declare -F "$pos" >/dev/null; then "$pos" || return 1; fi
}

# ---------- Resumo ----------
# Tudo o que um módulo instala, linha por linha
detalhar() { # id
  local id="$1" p
  for p in ${MOD_HOME[$id]}; do echo "      arquivo  ~/$p"; done
  for p in ${MOD_ETC[$id]}; do echo "      sistema  /etc/$p (sudo)"; done
  for p in ${MOD_PACOTES[$id]}; do echo "      pacote   $p"; done
  for p in ${MOD_SERVICOS[$id]}; do echo "      serviço  $p (systemctl --user enable --now)"; done
  [ -n "${MOD_EXTRA[$id]}" ] && echo "      extra    ${MOD_EXTRA[$id]}"
  [ -n "${MOD_DEPS[$id]}" ] && echo "      precisa  ${MOD_DEPS[$id]}"
  return 0
}

listar() {
  local id
  for id in "${MODULOS[@]}"; do
    printf '  %-14s [%s] %s\n' "$id" "${MOD_PADRAO[$id]}" "${MOD_DESC[$id]}"
    detalhar "$id"
  done
}

# ---------- Menu ----------
usar_whiptail() { command -v whiptail >/dev/null && [ -t 0 ] && [ -t 1 ]; }

menu_texto() {
  local id i r
  while true; do
    echo; echo "O que instalar (número alterna, Enter confirma, q sai):"
    i=1
    for id in "${MODULOS[@]}"; do
      printf '  %2d [%s] %-14s %s\n' $i "$(marcado "$id" && echo x || echo ' ')" "$id" "${MOD_DESC[$id]}"
      i=$((i + 1))
    done
    read -rp "> " r
    case "$r" in
      '') return 0 ;;
      q) return 1 ;;
      *[!0-9]*) ;;
      *) id="${MODULOS[$((r - 1))]}"
         [ -n "$id" ] && { if marcado "$id"; then unset "SEL[$id]"; else SEL[$id]=1; fi; } ;;
    esac
  done
}

escolher_modulos() {
  if usar_whiptail; then
    local args=() saida id
    for id in "${MODULOS[@]}"; do
      args+=("$id" "${MOD_DESC[$id]}" "$(marcado "$id" && echo ON || echo OFF)")
    done
    saida=$(whiptail --title "caelestia-alucard" --separate-output --checklist \
      "Espaço marca/desmarca, Enter confirma.\nO resumo completo (arquivos, pacotes, serviços) aparece em seguida." \
      22 100 ${#MODULOS[@]} "${args[@]}" 3>&1 1>&2 2>&3) || exit 1
    SEL=(); for id in $saida; do SEL[$id]=1; done
  else
    menu_texto || exit 1
  fi
}

resolver_deps() {
  local mudou=1 id d
  while [ $mudou = 1 ]; do
    mudou=0
    for id in "${!SEL[@]}"; do
      for d in ${MOD_DEPS[$id]}; do
        if [ -z "${SEL[$d]}" ]; then
          echo "   $id precisa de $d — incluído"
          SEL[$d]=1; mudou=1
        fi
      done
    done
  done
}

ajuda() {
  cat <<EOF
Uso: $(basename "$0") [opções]

Sem opções abre o menu. Com qualquer uma destas, roda sem menu:
  --tudo              todos os módulos (inclusive os desmarcados por padrão)
  --padrao            os módulos marcados por padrão
  --sem-rgb           os padrão, menos os rgb-*
  --so  a,b,...       só esses módulos
  --sem a,b,...       os padrão menos esses
Outras:
  --simular           só mostra o que seria feito
  --sem-reiniciar     não reinicia o shell no fim
  --listar            lista os módulos e tudo o que cada um instala
  --ajuda

Módulos:
$(for id in "${MODULOS[@]}"; do printf '  %-14s %s\n' "$id" "${MOD_DESC[$id]}"; done)
EOF
}

# ---------- Argumentos ----------
MENU=1 REINICIAR=1
for id in "${MODULOS[@]}"; do [ "${MOD_PADRAO[$id]}" = on ] && SEL[$id]=1; done
while [ $# -gt 0 ]; do
  case "$1" in
    --tudo) MENU=0; for id in "${MODULOS[@]}"; do SEL[$id]=1; done ;;
    --padrao) MENU=0 ;;
    --sem-rgb) MENU=0; for id in "${MODULOS[@]}"; do [[ $id == rgb-* ]] && unset "SEL[$id]"; done ;;
    --so) MENU=0; SEL=(); for id in $(lista_csv "$2"); do
            existe "$id" || { echo "Módulo desconhecido: $id"; exit 2; }; SEL[$id]=1; done; shift ;;
    --sem) MENU=0; for id in $(lista_csv "$2"); do
             existe "$id" || { echo "Módulo desconhecido: $id"; exit 2; }; unset "SEL[$id]"; done; shift ;;
    --simular) SIMULAR=1 ;;
    --sem-reiniciar) REINICIAR=0 ;;
    --listar) echo "Módulos ([on] = marcado por padrão):"; listar; exit 0 ;;
    -h|--ajuda|--help) ajuda; exit 0 ;;
    *) echo "Opção desconhecida: $1"; ajuda; exit 2 ;;
  esac
  shift
done

# ---------- Base ----------
# Numa instalação limpa falta o Caelestia base (Midnight: shell + cli) e os dots dele
# (config do Hyprland etc., aplicada pelo `caelestia install`). O CachyOS Hyprland ainda
# vem com o Noctalia, cujo noctalia-qs conflita com o quickshell do Midnight.
tem_base() { pacman -Q midnight-shell-git &>/dev/null || pacman -Q caelestia-shell &>/dev/null ||
             pacman -Q caelestia-shell-git &>/dev/null; }
DOTS_STATE="$HOME/.local/state/caelestia/dots-state.json"
if ! tem_base || [ ! -f "$DOTS_STATE" ]; then
  echo "Falta o Caelestia base: midnight-shell-git + midnight-cli-git e os dots dele (config do Hyprland)."
  echo "As mods ficam por cima dele: sem ele o shell não abre."
  pacman -Q noctalia-qs &>/dev/null && echo "O Noctalia (shell que veio com o sistema) vai ser removido: ele conflita com o Caelestia."
  if [ "$SIMULAR" = 1 ]; then
    echo "   [simular] removeria o Noctalia, instalaria o paru (se faltar), midnight-shell-git midnight-cli-git e rodaria caelestia install"
  else
    r=s
    [ "$MENU" = 1 ] && read -rp "Instalar agora (compila do AUR, demora)? [S/n] " r
    if [[ ! "$r" =~ ^[nN] ]]; then
      noctalia=$(pacman -Qq noctalia-shell noctalia-qs 2>/dev/null)
      if [ -n "$noctalia" ]; then
        sudo pacman -R --noconfirm $noctalia || sudo pacman -Rdd --noconfirm $noctalia
      fi
      if ! tem_base && garantir_aur_helper; then
        # O repo do CachyOS tem o noctalia-qs "provendo" quickshell-git: sem pedir o do AUR
        # explicitamente, o paru escolhe ele e trava no conflito com o midnight-shell-git
        pacman -Q quickshell-git &>/dev/null ||
          "$(aur_helper)" -S --needed --noconfirm aur/quickshell-git
        "$(aur_helper)" -S --needed --noconfirm midnight-shell-git midnight-cli-git
      fi
      if tem_base && [ ! -f "$DOTS_STATE" ] && command -v caelestia >/dev/null; then
        # O caelestia install pede pipewire-jack, que conflita com o jack2 do CachyOS;
        # com --noconfirm o pacman responde "não" e tudo falha. Troca antes (--ask=4 = sim no conflito)
        pacman -Q jack2 &>/dev/null && sudo pacman -S --needed --noconfirm --ask=4 pipewire-jack
        caelestia install --aur-helper "$(basename "$(aur_helper)")" --noconfirm
      fi
    fi
    if ! tem_base || [ ! -f "$DOTS_STATE" ]; then
      echo "Sem o Caelestia base não dá para continuar. Instale e rode o install.sh de novo:"
      echo "   paru -S midnight-shell-git midnight-cli-git && caelestia install"
      exit 1
    fi
  fi
fi

[ "$MENU" = 1 ] && escolher_modulos
resolver_deps

echo
echo "Vai instalar:"
for id in "${MODULOS[@]}"; do
  marcado "$id" || continue
  printf '  ✔ %-14s %s\n' "$id" "${MOD_DESC[$id]}"
  detalhar "$id"
done
pulados=$(for id in "${MODULOS[@]}"; do marcado "$id" || printf '%s ' "$id"; done)
[ -n "$pulados" ] && echo "Pulando: $pulados"
[ ${#SEL[@]} -eq 0 ] && { echo "Nada marcado."; exit 0; }
[ "$SIMULAR" = 1 ] && echo "(modo simular: nada será alterado)"
echo "Backup do que for sobrescrito: $BACKUP"

if [ "$MENU" = 1 ] && [ "$SIMULAR" = 0 ]; then
  read -rp "Continuar? [S/n] " r
  [[ "$r" =~ ^[nN] ]] && exit 1
fi

# RGB desmarcado numa máquina que já tem o RGB rodando
if [ "$SIMULAR" = 0 ] && ! marcado rgb-openrgb && [ "$MENU" = 1 ] &&
   systemctl --user -q is-enabled openrgb-server.service 2>/dev/null; then
  read -rp "O RGB está ativo nesta máquina. Desativar openrgb-server e caelestia-rgb? [s/N] " r
  [[ "$r" =~ ^[sS] ]] && systemctl --user disable --now caelestia-rgb.service openrgb-server.service
fi

precisa_sudo=0
for id in "${!SEL[@]}"; do
  [ -n "${MOD_ETC[$id]}" ] && precisa_sudo=1
  for p in ${MOD_PACOTES[$id]}; do pacman -Q "$p" &>/dev/null || precisa_sudo=1; done
done
[ "$SIMULAR" = 0 ] && [ $precisa_sudo = 1 ] && { sudo -v || exit 1; }

# ---------- Execução ----------
declare -A RESULTADO=()
for id in "${MODULOS[@]}"; do
  marcado "$id" || continue
  echo; echo "==> $id — ${MOD_DESC[$id]}"
  if ( set -e; instalar_modulo "$id" ); then RESULTADO[$id]=ok; else RESULTADO[$id]=erro; fi
done

# O Caelestia Update lê daqui onde está o repo e quais módulos copiar nas atualizações
if [ "$SIMULAR" = 0 ]; then
  estado="$HOME/.local/state/caelestia-alucard"
  mkdir -p "$estado"
  echo "$REPO" > "$estado/repo"
  { cat "$estado/modulos" 2>/dev/null
    for id in "${!RESULTADO[@]}"; do [ "${RESULTADO[$id]}" = ok ] && echo "$id"; done
  } | sort -u > "$estado/modulos.tmp" && mv "$estado/modulos.tmp" "$estado/modulos"
fi

servicos=()
for id in "${MODULOS[@]}"; do
  [ "${RESULTADO[$id]}" = ok ] && servicos+=(${MOD_SERVICOS[$id]})
done
echo; echo "==> Serviços"
run systemctl --user daemon-reload
[ ${#servicos[@]} -gt 0 ] && run systemctl --user enable --now "${servicos[@]}"

if [ "$REINICIAR" = 1 ] && [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && marcado shell; then
  echo; echo "==> Reiniciando o shell"
  run qs -c caelestia kill
  [ "$SIMULAR" = 0 ] && sleep 1
  run qs -c caelestia -n -d
  if [ "$SIMULAR" = 0 ]; then
    sleep 2
    qs -c caelestia ipc show &>/dev/null || echo "   o shell não subiu; rode: qs -c caelestia -n -d"
  fi
fi

echo; echo "Resultado:"
falhas=0
for id in "${MODULOS[@]}"; do
  case "${RESULTADO[$id]}" in
    ok) echo "  ✔ $id" ;;
    erro) echo "  ✘ $id"; falhas=1 ;;
  esac
done
[ -d "$BACKUP" ] && echo "Backup em $BACKUP"
exit $falhas
