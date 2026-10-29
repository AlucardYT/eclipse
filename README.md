# Eclipse

Shell para Hyprland feito em [Quickshell](https://quickshell.org), com instalador gráfico e plugins.

O Eclipse nasceu como fork do [Caelestia](https://github.com/caelestia-dots/shell) (soramanew e colaboradores), passando pelo [MiDnight](https://github.com/dim-ghub/midnight-shell) (dim-ghub e colaboradores), que hoje não é mais mantido. A partir da base `midnight-shell r3277.4bf39b4` / `midnight-cli r768.17010c4` / `caelestia-dots 158ac30` ele segue sozinho, sem acompanhar nenhum dos três. Licença GPL-3.0, como os originais.

## Instalar

O repo é privado: aceite o convite do Alucard no GitHub antes.

```bash
curl -fsSL … | bash        # ou, com o repo já baixado:
~/Projetos/eclipse/instalar.sh
```

O `instalar.sh` instala o necessário para o instalador (git, gh, GTK), baixa o repo em `~/Projetos/eclipse` e abre o **assistente**: escolha dos plugins → configuração do sistema (Hyprland, fish, foot… opcional) → resumo do que vai ser feito → instalação num terminal (o sudo pede a senha lá). Quem já usa o Caelestia tem as configurações trazidas automaticamente (veja *Migração*).

Depois de instalado, o mesmo app vira o **Eclipse Central** (`eclipse-central`): liga/desliga plugins, traz atualizações do Eclipse e instala os outros projetos do Alucard.

Sem janela:

```bash
cd ~/Projetos/eclipse/instalador
python3 -m eclipse_central listar              # plugins
python3 -m eclipse_central plano [ids…]        # o que seria feito
python3 -m eclipse_central instalar --aqui     # instala os padrão neste terminal
```

## Estrutura

| Pasta | O que tem |
|---|---|
| `shell/` | o shell em QML (`~/.config/quickshell/eclipse` é um link para cá) |
| `plugin/`, `extras/`, `CMakeLists.txt` | plugin C++ do QML (`Eclipse.*`) e o helper `version` |
| `cli/` | a CLI `eclipse` (wallpaper, esquema de cores, gravação, IPC, dots…) |
| `dots/` | config do sistema (Hyprland, fish, foot, temas); publicada na branch `eclipse-dots`, que o `eclipse install` usa |
| `plugins/<id>/` | `plugin.json` + `home/` + `etc/` + `pos.sh` de cada plugin |
| `instalador/eclipse_central/` | assistente + Eclipse Central (GTK4/libadwaita) |
| `pkg/PKGBUILD` | pacote `eclipse-git` (plugin + CLI; traz `/usr/bin/caelestia` como atalho para scripts antigos) |
| `ferramentas/` | scripts de desenvolvimento e de migração |

## Plugins

`plugins/<id>/plugin.json`:

```json
{
  "nome": "Relógio do end-4", "descricao": "…",
  "tipo": "shell",            // shell = liga/desliga dentro do shell; sistema = arquivos/serviços
  "padrao": true, "obrigatorio": false,
  "deps": ["base"], "pacotes": ["python"], "servicos": [],
  "home": [".config/illogical-impulse"],   // copiados de home/ (@HOME@ vira a home)
  "etc": [],                                // copiados de etc/ com sudo
  "shell": ["end4"],                        // chave lida por shell/services/Plugins.qml
  "preservar": [".config/illogical-impulse"], // configs que não são sobrescritas se já existem
  "extra": "o que o pos.sh faz"
}
```

Plugins de shell desligados ficam em `~/.config/eclipse/plugins.json` (`{"desligados": [...]}`); o shell lê esse arquivo e não carrega nada do que está desligado.

## Migração do Caelestia

`ferramentas/migrar-de-caelestia.sh` (o instalador roda sozinho quando acha `~/.config/caelestia`): guarda antes um pacote com os mesmos arquivos do midnight, move `~/.config|.local/state|.cache|.local/share/caelestia` para `eclipse` (deixa links no lugar antigo), troca os atalhos `caelestia:*` do Hyprland e do controle do Xbox, passa as senhas do secret-tool e tira do lugar o shell e os scripts antigos. Tudo que sai do lugar fica em `~/.local/share/eclipse-migracao/`.

`ferramentas/voltar-para-caelestia.sh` desfaz.

## Desenvolver

```bash
cmake -B build -G Ninja -DENABLE_MODULES="extras;plugin" && cmake --build build
ferramentas/testar-qml.sh --build      # compila os .qml (e o shell.qml) contra o plugin de build/
cd pkg && makepkg -si                  # instala o pacote
ferramentas/enviar.sh                  # traz os arquivos dos plugins da home, commita e envia
```
