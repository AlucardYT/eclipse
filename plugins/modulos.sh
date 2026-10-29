# Manifesto dos módulos — lido pelo install.sh e pelo atualizar.sh.
# Cada módulo:
#   MOD_DESC[id]     descrição curta (aparece no menu)
#   MOD_PADRAO[id]   on/off (marcado no menu por padrão)
#   MOD_HOME[id]     caminhos relativos à home, guardados em modulos/<id>/home/
#   MOD_ETC[id]      caminhos relativos a /etc, guardados em modulos/<id>/etc/ (precisa sudo)
#   MOD_PACOTES[id]  pacotes do pacman/AUR
#   MOD_SERVICOS[id] serviços systemd --user ativados no fim
#   MOD_EXTRA[id]    o que mais o módulo faz (texto livre, aparece no resumo)
#   MOD_DEPS[id]     módulos puxados junto
# Hooks opcionais no install.sh: pos_<id_com_underscore> roda depois de copiar.

MODULOS=(shell update painel end4 cores hooks terminal cmatrix-clock cursor rgb-openrgb rgb-wallpaper rgb-consertar sddm gcal)

declare -A MOD_DESC MOD_PADRAO MOD_HOME MOD_ETC MOD_PACOTES MOD_SERVICOS MOD_EXTRA MOD_DEPS

MOD_DESC[shell]="Shell Caelestia modificado (lock 2D, Nexus, dock, gravação, OSD por app, teclado de emojis)"
MOD_PADRAO[shell]=on
MOD_HOME[shell]=".config/caelestia/shell.json .config/caelestia/i18n.json .config/caelestia/extras.json .config/caelestia/dock.json .config/caelestia/cli.json .config/caelestia/hypr-user.lua .config/caelestia/hypr-vars.lua .config/caelestia/end4-binddesc.lua .local/bin/caelestia-sync .local/bin/caelestia-we-capas .local/share/applications/caelestia-nexus.desktop"
MOD_PACOTES[shell]="wtype gamescope ffmpeg python-pillow python-numpy"
MOD_EXTRA[shell]="clona AlucardYT/caelestia-shell em ~/.config/quickshell/caelestia (branches main + upstream)"

MOD_DESC[update]="Caelestia Update: app pra ver e adicionar commits novos do Midnight e do GitHub do Alucard no shell"
MOD_PADRAO[update]=on
MOD_HOME[update]=".local/share/caelestia-update .local/bin/caelestia-update .local/share/applications/caelestia-update.desktop"
MOD_PACOTES[update]="python-gobject libadwaita git github-cli"
MOD_DEPS[update]="shell"

MOD_DESC[painel]="Painel de jogo (Super+G / Guide do controle): painel-daemon em Rust + config (a interface vem no shell, em modules/painel)"
MOD_PADRAO[painel]=on
MOD_HOME[painel]=".config/caelestia/painel.json .local/bin/painel-daemon .config/systemd/user/painel-daemon.service"
MOD_PACOTES[painel]="inter-font"
MOD_SERVICOS[painel]="painel-daemon.service"
MOD_EXTRA[painel]="código do daemon em ~/Projetos/painel-daemon (instalar.sh compila com cargo); usuário precisa estar no grupo input para ler o controle"
MOD_DEPS[painel]="shell"

MOD_DESC[end4]="Config do relógio do end-4 (o código vem no shell, em modules/end4)"
MOD_PADRAO[end4]=on
MOD_HOME[end4]=".config/illogical-impulse .local/bin/end4-start"
MOD_PACOTES[end4]="python"
MOD_EXTRA[end4]="venv ~/.local/state/quickshell/.venv com numpy + opencv-python-headless (posição automática do relógio)"
MOD_DEPS[end4]="shell"

MOD_DESC[cores]="Sistema de cores: ajuste de wallpaper cinza + executor de hooks"
MOD_PADRAO[cores]=on
MOD_HOME[cores]=".local/bin/caelestia-hooks .config/systemd/user/caelestia-hooks.path .config/systemd/user/caelestia-hooks.service"
MOD_SERVICOS[cores]="caelestia-hooks.path"
MOD_EXTRA[cores]="caelestia_tweaks.py + .pth no site-packages do usuário (python3 -m site --user-site)"

MOD_DESC[hooks]="Hooks de cor: foot, MangoHud, Spotify, Prism, starship, fastfetch, cursor, Discord (system24)"
MOD_PADRAO[hooks]=on
MOD_HOME[hooks]=".config/caelestia/hooks.d .config/caelestia/system24.template.css"
MOD_DEPS[hooks]="cores"

MOD_DESC[terminal]="Terminal: fish (saudação, repaint), starship estilo end-4, foot, fastfetch planeta"
MOD_PADRAO[terminal]=on
MOD_HOME[terminal]=".config/fish/conf.d/caelestia-repaint.fish .config/fish/conf.d/planet.fish .config/fish/functions/fish_greeting.fish .config/starship.template.toml .config/foot .config/fastfetch"
MOD_PACOTES[terminal]="fish starship foot fastfetch"

MOD_DESC[cmatrix-clock]="cmatrix e clock-rs com o gradiente do wallpaper (binários prontos)"
MOD_PADRAO[cmatrix-clock]=on
MOD_HOME[cmatrix-clock]=".local/bin/cmatrix .local/bin/clock-rs"

MOD_DESC[cursor]="Cursor W11-Dynamic que muda de cor com o wallpaper"
MOD_PADRAO[cursor]=on
MOD_HOME[cursor]=".local/share/icons/W11-Dynamic .local/bin/w11-cursors"
MOD_EXTRA[cursor]="define o tema de cursor W11-Dynamic (gsettings + hyprctl setcursor)"

MOD_DESC[rgb-openrgb]="RGB: OpenRGB + i2c-dev + servidor em segundo plano"
MOD_PADRAO[rgb-openrgb]=on
MOD_HOME[rgb-openrgb]=".config/OpenRGB .config/systemd/user/openrgb-server.service"
MOD_ETC[rgb-openrgb]="modules-load.d/i2c-dev.conf"
MOD_PACOTES[rgb-openrgb]="openrgb"
MOD_SERVICOS[rgb-openrgb]="openrgb-server.service"
MOD_EXTRA[rgb-openrgb]="carrega o módulo i2c-dev agora (sudo modprobe i2c-dev)"

MOD_DESC[rgb-wallpaper]="RGB: caelestia-rgb (cor do wallpaper, modos/brilho pelo Nexus)"
MOD_PADRAO[rgb-wallpaper]=on
MOD_HOME[rgb-wallpaper]=".local/bin/caelestia-rgb .config/caelestia-rgb .config/systemd/user/caelestia-rgb.service"
MOD_PACOTES[rgb-wallpaper]="python"
MOD_SERVICOS[rgb-wallpaper]="caelestia-rgb.service"
MOD_EXTRA[rgb-wallpaper]="venv ~/.local/share/caelestia-rgb/venv com openrgb-python"
MOD_DEPS[rgb-wallpaper]="rgb-openrgb"

MOD_DESC[rgb-consertar]="RGB: atalho \"Consertar RGB\" (reinicia os serviços)"
MOD_PADRAO[rgb-consertar]=on
MOD_HOME[rgb-consertar]=".local/bin/consertar-rgb .local/share/applications/consertar-rgb.desktop"
MOD_DEPS[rgb-consertar]="rgb-wallpaper"

MOD_DESC[sddm]="Login pelo SDDM no visual do lock do boot (espaço 2D, cores do wallpaper) no lugar do autologin"
MOD_PADRAO[sddm]=off
MOD_HOME[sddm]=".local/bin/ligar-sddm .local/bin/voltar-autologin"
MOD_ETC[sddm]="sddm.conf.d/caelestia.conf sddm/caelestia-xsetup"
MOD_PACOTES[sddm]="sddm xorg-setxkbmap"
MOD_EXTRA[sddm]="tema em /usr/share/sddm/themes/caelestia-espaco (cores via hooks.d/sddm); desliga o autologin do tty1 e ativa sddm.service (desfazer: voltar-autologin)"
MOD_DEPS[sddm]="shell hooks"

MOD_DESC[gcal]="Agenda do Google no painel (você coloca suas URLs iCal depois)"
MOD_PADRAO[gcal]=off
MOD_HOME[gcal]=".config/caelestia/gcal"
MOD_EXTRA[gcal]="cria ~/.config/caelestia/google-calendar.json vazio (as URLs iCal são secretas e não vão pro repo)"
