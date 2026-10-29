# caelestia-alucard

As mods que fizemos no Caelestia (midnight-shell), separadas do backup pessoal (`dotfiles`) e com um instalador por módulos. Elas ficam por cima do `midnight-shell-git` + `midnight-cli-git`.

## Instalar

Os repos são privados: primeiro o Alucard te convida no GitHub (caelestia-alucard e caelestia-shell) e você aceita os convites no e-mail ou em github.com/notifications.

```bash
sudo pacman -S --needed github-cli git
gh auth login
gh repo clone AlucardYT/caelestia-alucard ~/Projetos/caelestia-alucard
~/Projetos/caelestia-alucard/install.sh
```

Abre um menu de caixas. Depois de escolher aparece **"Vai instalar:"** com cada arquivo, pacote, serviço e passo com sudo de cada módulo, e só então pede confirmação. O que for sobrescrito vai para `~/.cache/caelestia-alucard/backup-<data>/`.

Sem menu:

| Comando | Faz |
|---|---|
| `./install.sh --listar` | lista os módulos e tudo o que cada um instala |
| `./install.sh --simular --padrao` | mostra o que faria, sem mudar nada |
| `./install.sh --padrao` | os módulos marcados por padrão |
| `./install.sh --tudo` | todos, inclusive `gcal` |
| `./install.sh --sem-rgb` | os padrão menos o RGB |
| `./install.sh --so rgb-wallpaper` | só esse (as dependências entram sozinhas) |
| `./install.sh --sem cursor,end4` | os padrão menos esses |

## Módulos

| Módulo | O que instala |
|---|---|
| `shell` | clona `AlucardYT/caelestia-shell` em `~/.config/quickshell/caelestia` (lock 2D do primeiro boot, Nexus reorganizado, dock, barra de gravação, OSD por app, captura com barra de ferramentas) + `shell.json`, `extras.json`, `dock.json`, `cli.json`, `hypr-user.lua`, `hypr-vars.lua`, `end4-binddesc.lua`, `caelestia-sync`, atalho do Nexus |
| `end4` | relógio/cheatsheet do end-4 (`~/.config/quickshell/end4`, `illogical-impulse`, `end4-start`) + venv com numpy/OpenCV para a posição automática |
| `cores` | `caelestia_tweaks.py` (cores certas em wallpaper cinza, fonte do Qt) + `caelestia-hooks` e `caelestia-hooks.path` |
| `hooks` | `hooks.d`: foot, MangoHud, Spotify (spicetify), Prism Launcher, starship, fastfetch, cursor |
| `terminal` | fish (saudação com planeta, repaint ao vivo), `starship.template.toml`, foot, fastfetch |
| `cmatrix-clock` | `cmatrix` e `clock-rs` compilados com o gradiente do wallpaper |
| `cursor` | cursor `W11-Dynamic` + gerador `w11-cursors` |
| `rgb-openrgb` | **pacote `openrgb`**, `/etc/modules-load.d/i2c-dev.conf` + `modprobe i2c-dev` (sudo), `~/.config/OpenRGB`, serviço `openrgb-server` |
| `rgb-wallpaper` | `caelestia-rgb` (cor do wallpaper; modos dinâmico/arco-íris/fixo, brilho e saturação pelo Nexus › Extras), venv com `openrgb-python`, serviço `caelestia-rgb`. Puxa `rgb-openrgb` |
| `rgb-consertar` | atalho "Consertar RGB" (fecha a GUI do OpenRGB e reinicia os dois serviços). Puxa `rgb-wallpaper` |
| `gcal` | agenda do Google no painel (desmarcado por padrão). Cria `~/.config/caelestia/google-calendar.json` vazio; coloque nele as URLs iCal secretas das suas agendas |

Observações do RGB:
- Não abra a GUI do OpenRGB com o serviço rodando, porque as cores quebram. Se acontecer, use "Consertar RGB".
- Se o RGB ficar desmarcado numa máquina que já tem os serviços ativos, o instalador pergunta se quer desativá-los.

## Receber atualizações

Abra o **Caelestia Update** (menu de apps ou `caelestia-update`). Ele mostra cada mudança que o Alucard mandou e o que ela mexe. Você adiciona uma por uma ou clica em **Atualizar tudo**. Só os arquivos dos módulos que você instalou são copiados. Se a atualização trouxer pacote ou serviço novo, ele avisa pra rodar o `install.sh` de novo.

## Atualizar o repo (daqui pra frente)

As mudanças nas mods vão para **este** repo, não para o `dotfiles`:

```bash
~/Projetos/caelestia-alucard/atualizar.sh
```

Copia do sistema para `modulos/<id>/`, faz commit + push daqui e do `caelestia-shell`. O `~/Projetos/dotfiles/salvar.sh` já chama ele. Nos arquivos de texto a home vira `@HOME@`, e o instalador troca pela home de quem instala.

Para mexer num módulo, edite `modulos.sh`: caminhos (`MOD_HOME`, `MOD_ETC`), pacotes, serviços e dependências. Passos especiais ficam em `pos_<id>` no `install.sh`.

Para trazer uma versão nova do midnight-shell para o shell modificado: `caelestia-sync`.
