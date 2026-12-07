# Migração completa do Nexus para Configurações

Documento de execução. Você vai levar **tudo** o que existe no Nexus (`shell/modules/nexus/`, ~23,7 mil linhas, 17 páginas, ~70 subpáginas) para o app novo de Configurações (`shell/modules/settings/`, Super+I). No fim, o Nexus deixa de existir. Isso inclui pasta, janela, atalho, `.desktop` e referências.

Você vai trabalhar sozinho, sem ninguém para responder perguntas. Siga as fases na ordem. Faça um commit por etapa. Não pare no meio, a não ser numa das **condições de parada** (seção 9).

---

## 0. Regras de ouro

1. **Nenhuma função some.** Cada linha de config que o Nexus edita precisa ter um lugar no app novo antes do Nexus ser apagado. Isso vale para cada toggle, slider, lista, diálogo e ação. A tabela da seção 4 é o checklist: marque cada linha.
2. **Não invente API.** Não invente nada de Quickshell, Hyprland ou do plugin `Eclipse.*`. Se uma página do Nexus já faz algo funcionar, **reaproveite o código dela** em vez de reescrever. Se precisar de uma API nova, confira nos fontes (`plugin/src/Eclipse/**`) ou na documentação do Quickshell instalada.
3. **Primeiro porte, depois estilo.** Mover o código funcionando vem antes de deixar bonito. O polimento visual é a fase 7 e não pode quebrar comportamento.
4. **Config simples vira schema. UI complexa vira seção.**
   - Toggle, slider ou escolha ligada a um valor de config vira entrada em `shell/settings/*.json`. Assim ganha busca, desfazer, reset e destaque de graça.
   - Listas de dispositivos, redes, pickers, canvas de monitores, diálogos e editores de keybind viram uma **seção customizada** em QML (seção 3.2).
   - Não deixe a mesma opção em dois lugares. Se o schema já tem a opção, a linha do Nexus é descartada.
5. **i18n.** Todo texto visível passa por `Tr.tr("texto em inglês")`, com entrada em `shell/i18n/pt_BR.json`. A interface é em PT-BR por padrão: nenhum texto pode ficar sem tradução.
6. **Não quebre o shell em uso.** `~/.config/quickshell/eclipse` aponta para `shell/` deste repo, então cada arquivo salvo recarrega o shell real. Ao final de cada fase, o shell precisa subir sem erro no log.
7. **Commits:** em inglês, no imperativo e curtos, no estilo do `git log`. Exemplo: `Move Network into Configurações`. Termine cada mensagem com:
   ```
   Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
   ```
   Não faça push para `main` sem o dono pedir. Trabalhe na branch `nexus-migration`.
8. **Mantenha compatibilidade de config.** Não renomeie chaves já gravadas no `shell.json` do usuário. Por exemplo, `GlobalConfig.nexus.*` e `Tokens.sizes.nexus.*` **continuam existindo**. Só muda quem lê essas chaves.

---

## 1. Mapa do terreno (estado atual, commit `8ba1341`)

### Nexus
| Arquivo | Papel |
|---|---|
| `nexus/WindowFactory.qml` | singleton que cria o `FloatingWindow` do Nexus. `create()`, `openPage(p, s)`, `close()` |
| `nexus/Nexus.qml` | layout com moldura blob, `NavPane` à esquerda e `Pages` à direita. Tem modo `compact`, usado no popout da barra |
| `nexus/NexusState.qml` | estado de navegação: `currentPageIdx`, `subPageIdxStack`, `openSubPage(idx)`, `closeSubPage()`, `openSearchResult(p, s)`, `targetScreen` e os seletores `selectedBtDevice`, `selectedApp`, `selectedNetworkSsid`, `selectedEthernetInterface`, `networkDetailsFromSaved`, `editingVpnIndex`, `selectedWallpaperCategory`, `wallpaperFilterType` e `justUnlockedDevMode` |
| `nexus/PageRegistry.qml` | metadados das 17 páginas: label, ícone, categoria e flags `developerOnly`, `oculta`, `editor` e `primeiro` |
| `nexus/PageCompRegistry.qml` | `pageComps[p]` é um `StackPage` com as subpáginas em ordem. O índice da subpágina é o `s` |
| `nexus/SearchIndex.js` | índice de busca gerado: `{p, s, t, n}` para cada texto das páginas |
| `nexus/navpane/NavLocations.qml` | navegação lateral, busca e atalho para o Editor (`editorSection(p, s)`) |
| `nexus/navpane/MonitorTargetSelector.qml` | escolhe o monitor alvo da config **por tela** (`GlobalConfig.forScreen`). Recurso que precisa ser mantido |
| `nexus/common/*` | 27 componentes de linha: `ToggleRow`, `SliderRow`, `SelectRow`, `StepperRow`, `TextFieldRow`, `ListEditor`, `ColourPicker`, `PaletteSection`, `ConnectedRect`, `StackPage`, `PageBase`, `PerMonitorStatusChip`, etc. |

### Mapa de páginas (`p` / `s`)
```
p0  Personalizar      s0 WallpaperAndStyle  s1 WallpaperSelect  s2 WallpaperCategory  s3 ColourSelect
p1  Área de trabalho  s0 BackgroundPage  s1 DesktopClock  s2 DesktopLyrics  s3 Visualiser  s4 End4Clock  s5 WallpaperBeat  s6 Parallax
p2  Shell Tokens*     s0 TokensPage  s1 RoundingSpacing  s2 FontSizes  s3 BarDashboard  s4 WindowLock  s5 ShellElements   (*developerOnly)
p3  Rede              s0 NetworkPage  s1 EthernetDetail  s2 AddNetwork  s3 NetworkDetail  s4 AddVpn  s5 AllNetworks  s6 SavedNetworks
p4  Bluetooth         s0 BluetoothPage  s1 BtDeviceInfo  s2 BluetoothPairing
p5  Áudio             s0 AudioPage  s1 AppVolumes  s2 SoundThemePage
p6  Painéis           s0 PanelsPage  s1 DashboardPanel  s2 TaskbarPanel  s3 LauncherPanel  s4 SidebarPanel  s5 UtilitiesPanel
                      s6 BarComponents  s7 BarWorkspaces  s8 BarActiveWindow  s9 BarTray  s10 BarStatusIcons  s11 BarClock
                      s12 BarDock  s13 BarGithub  s14 BarSpotify  s15 DockPanel  s16 CheatsheetPanel
p7  Apps              s0 AppsPage  s1 AllApps  s2 AppInfo
p8  Inicialização     s0 StartupPage
p9  Hyprland          s0 HyprlandPage  s1 HyprVariablesPage  s2 HyprKeybindsPage  s3 UserConfigPage
p10 Serviços          s0 ServicesPage  s1 Notifications  s2 GameMode  s3 GameModeTargets  s4 Arpc  s5 Pip  s6 QuickShare
p11 Telas             s0 DisplaysPage  s1 WorkspacesPage  s2 WorkspaceRulePage
p12 Plugins           s0 PluginsPage
p13 Painel de jogo    s0 GamePanelPage
p14 Idioma e região   s0 LanguageAndRegion
p15 Sobre             s0 AboutPage
p16 Início            s0 HomePage
```

### Quem chama o Nexus de fora (todos precisam ser trocados)
| Onde | O quê |
|---|---|
| `shell/modules/Shortcuts.qml:20-25` | `CustomShortcut name: "nexus"` → `WindowFactory.create()` |
| `shell/modules/Shortcuts.qml:330-344` | `IpcHandler target: "nexus"`: `open()`, `openPage(p, s)`, `close()` |
| `shell/modules/settings/SettingsUi.qml` | `nexusPages`, `openNexus()` e `import qs.modules.nexus` |
| `shell/modules/settings/CategoryPage.qml:111-149` | faixa "Ainda no Nexus / Abrir no Nexus" |
| `shell/modules/editor/SidePanel.qml:23,41-75,92-100` | `openNexus(p, s)` **incuba páginas do Nexus dentro do painel do editor** (`PageCompRegistry` + `NexusState`) |
| `shell/modules/editor/sections/{Bar,Style,Wallpaper,Dock}Section.qml` | botões `root.panel.openNexus(p, s)` |
| `shell/modules/editor/sections/{Bar,Widgets,WidgetAppearance,Style,Wallpaper,Dock}Section.qml` | `import qs.modules.nexus.common` (usam os componentes de linha) |
| `shell/modules/bar/popouts/Wrapper.qml:9,21-24,150-170` | popout "destacado" (`detachedMode === "any"`) que embute `Nexus { compact: true }` nas páginas appearance/network/bluetooth/audio |
| `shell/modules/utilities/cards/Toggles.qml:12,160` | `WindowFactory.create()` |
| `shell/modules/sidebar/Header.qml:17,326` | `Nexus.WindowFactory.create()` |
| `shell/services/KeyboardLayouts.qml:81` | texto "Gerado pelo Nexus › Idioma e região › Teclado" |
| `plugins/base/home/.config/eclipse/hypr-user.lua:8,95-96,163` | atalho `SUPER + SHIFT + I` → `eclipse:nexus` e comentários |
| `plugins/base/home/.local/share/applications/eclipse-nexus.desktop` | `Exec=qs -c eclipse ipc call nexus open` |
| `plugins/base/plugin.json:3,32` | descrição e lista de arquivos com o `.desktop` |
| `plugins/base/home/.config/eclipse/shell.json:268` | `eclipse-nexus` nos favoritos do launcher |
| `plugins/rgb-wallpaper/plugin.json:3` | descrição "modos/brilho pelo Nexus" |
| `plugin/src/Eclipse/Config/launcherconfig.hpp:141` | ação do launcher `eclipse shell nexus open` (precisa recompilar o plugin) |
| `tools/migrate-from-caelestia.sh:89` | só cita `caelestia-nexus.desktop` (migração antiga). **Não mexa** |

### App novo (Configurações)
| Arquivo | Papel |
|---|---|
| `settings/SettingsUi.qml` | singleton: `categories`, `page`, `show/go/reveal`, `query`/`results`, `recent`/`undo`, IPC `config` (`open`, `close`, `toggle`, `reveal`, `search`) |
| `settings/SettingsWindow.qml`, `SettingsPanel.qml`, `Rail.qml` | janela 1480×900, rail com busca e categorias |
| `settings/CategoryPage.qml` | lista os `FeatureCard` da categoria, em colunas balanceadas. A categoria `appearance` ganha o `AppearanceHero` |
| `settings/FeatureCard.qml` / `SettingRow.qml` | card por feature e linha por entrada do schema. **`SettingRow` só desenha `bool`, `int`, `real` e `choice`**. Os tipos `text`, `color` e `list` são aceitos pelo `Settings.qml`, mas não têm controle |
| `services/Settings.qml` | carrega `features.json` → `settings/*.json`, com `get/set/reset/available/search`. Stores: `shell` (GlobalConfig), `tokens`, `extras`, `sunrice`, `dock`, `pauser`, `wallpapers`, `own` (`~/.config/eclipse/settings.json`) e `feature` |
| `services/Features.qml` + `shell/features.json` | 26 features, 8 com schema, 59 settings |
| `tools/check-features.py` | valida o registro, o schema e as traduções. **Rode depois de cada fase** (precisa sair 0) |

Categorias atuais: `home`, `appearance`, `desktop`, `bar`, `panels`, `media`, `devices`, `system`, `modules`.

---

## 2. Destino de cada página (decisão já tomada, não reabra)

| Nexus | Vai para (categoria → seção) | Tipo |
|---|---|---|
| p16 Início | `home`: junte com a `HomePage` nova o que só existe na antiga (atalhos rápidos e toggles que faltarem) | merge |
| p0 Personalizar (wallpaper, estilo, cores, `ColourSelect`) | `appearance` → seções "Wallpaper" (seletor completo com categorias e filtro) e "Cores" (`PaletteSection`/`ColourSelect`). Os toggles simples vão para o `appearance.json` | seção + schema |
| p2 Shell Tokens | `appearance` → seção "Avançado: tokens", visível só com `GlobalConfig.general.developerMode` | seção |
| p1 Área de trabalho | `desktop` → seções Relógio, Letras, Visualizador, Relógio end-4, WallBeat e Parallax. As opções simples vão para o schema das features `lyrics`, `end4clock`, `wallbeat` e `parallax` | schema + seção |
| p6 s2, s6–s14 Barra (Taskbar, Components, Workspaces, ActiveWindow, Tray, StatusIcons, Clock, Dock, Github, Spotify) | `bar`. Complete o `bar.json`. A ordem dos componentes (`BarComponents`) vira seção | schema + seção |
| p6 s1, s3, s4, s5, s15, s16 (Dashboard, Launcher, Sidebar, Utilities, Dock, Cheatsheet) | `panels` | schema + seção |
| p5 Áudio | `media` → seções "Saída e entrada", "Volume por app" e "Sons do sistema" | seção |
| p3 Rede | `devices` → seção "Rede" com subpáginas (detalhe Wi‑Fi, Ethernet, adicionar rede, VPN, todas, salvas) | seção + subpáginas |
| p4 Bluetooth | `devices` → seção "Bluetooth" com subpáginas (info do dispositivo, pareamento) | seção + subpáginas |
| p11 Telas | `devices` → seção "Telas" (canvas, escala, resolução e confirmação) + subpágina "Workspaces" e regras | seção + subpáginas |
| p7 Apps | `system` → seção "Apps" (padrões, favoritos, ocultos) + subpáginas Todos os apps e Info do app | seção + subpáginas |
| p8 Inicialização | `system` → seção "Inicialização" | seção |
| p9 Hyprland | `system` → seção "Hyprland" + subpáginas Variáveis, Atalhos e Config do usuário | seção + subpáginas |
| p10 Serviços | Notificações, Modo jogo e alvos → `system`. Arpc → feature `discordrpc` (`system`). PiP → feature `pip`. QuickShare → feature `quickshare` (`devices`) | seção/schema |
| p12 Plugins | `system` → seção "Plugins" | seção |
| p13 Painel de jogo | `system` → feature `gamepanel` | schema + seção |
| p14 Idioma e região | `system` → seção "Idioma e região" (idioma, região, unidades, clima, layouts de teclado) | seção |
| p15 Sobre | `system` → seção "Sobre", no fim. Mantenha o gesto que liga o modo desenvolvedor (`justUnlockedDevMode`) | seção |

Ajuste as descrições das categorias em `SettingsUi.categories` para refletir o conteúdo novo. Por exemplo: `devices` = "Rede, Bluetooth, telas, celular e compartilhamento"; `media` = "Som, players, ilha de música e letras"; `system` = "Apps, inicialização, Hyprland, serviços, idioma e sobre".

---

## 3. Arquitetura alvo (o que construir na fase 1)

### 3.1 Rotas e subpáginas
Hoje `SettingsUi.page` é só uma string de categoria. Troque por uma **rota**:

```
"<categoria>"                      → CategoryPage
"<categoria>/<seção>"              → rola até a seção e destaca
"<categoria>/<seção>/<subpágina>"  → empilha a subpágina por cima da categoria
```

- `SettingsUi.stack: var` é um array de `{ route, props }`. Use `push(route, props)`, `pop()` e `go(route)` (que limpa a pilha).
- A subpágina abre deslizando por cima, com um cabeçalho que tem botão voltar e trilha (`Dispositivos › Rede › Minha-Wi-Fi`). Esc ou o botão voltar fecham.
- `show(target)` e o IPC `config open <rota>` passam a aceitar rotas.
- Inclua `screenName` e o seletor de monitor: o alvo da config por tela (`targetScreen`) vira `SettingsUi.targetScreen`, com o `MonitorTargetSelector` no topo do rail ou no cabeçalho das categorias afetadas. O `screenName` hoje é gravado e nunca usado: aproveite esse campo.

### 3.2 Seções customizadas
Registre num arquivo novo, `shell/settings/sections.json`:

```json
[
  {
    "id": "network",
    "category": "devices",
    "title": "Network",
    "icon": "wifi",
    "component": "modules/settings/sections/network/NetworkSection.qml",
    "subpages": {
      "wifi": "modules/settings/sections/network/NetworkDetailPage.qml",
      "ethernet": "modules/settings/sections/network/EthernetDetailPage.qml",
      "add": "modules/settings/sections/network/AddNetworkPage.qml",
      "vpn": "modules/settings/sections/network/AddVpnPage.qml",
      "all": "modules/settings/sections/network/AllNetworksPage.qml",
      "saved": "modules/settings/sections/network/SavedNetworksPage.qml"
    },
    "feature": null,
    "developerOnly": false,
    "order": 10,
    "keywords": ["wifi", "wi-fi", "ethernet", "vpn", "internet"]
  }
]
```

- `CategoryPage` desenha os `FeatureCard` e as seções da categoria juntos, ordenados por `order`. Cada seção fica num card com o mesmo visual do `FeatureCard` (título, ícone e corpo), e o corpo é carregado por `Loader { source: Quickshell.shellPath(component) }`.
- Se `feature` estiver definida, a seção só aparece com a feature ligada (`Features.on`).
- `developerOnly` respeita `GlobalConfig.general.developerMode`.

### 3.3 Camada de compatibilidade `PageNav` (para portar sem reescrever)
As páginas do Nexus usam `nState.*` 53× `openSubPage`, 17× `closeSubPage`, 13× `targetScreen`, etc. Crie `shell/modules/settings/PageNav.qml` com **a mesma superfície** do `NexusState`, mas ligada ao `SettingsUi`:

- `openSubPage(idx)` → `SettingsUi.push(route da subpágina idx)`. Cada seção declara o mapa `idx → nome da subpágina`, com a mesma ordem do `StackPage` antigo, então o código da página não muda.
- `closeSubPage()` → `SettingsUi.pop()`.
- `targetScreen` → alias para `SettingsUi.targetScreen`.
- `screen`, `isWindow` (sempre `true`), `animatingContainer` (`false`).
- Os seletores `selectedBtDevice`, `selectedApp`, `selectedNetworkSsid`, `selectedEthernetInterface`, `networkDetailsFromSaved`, `editingVpnIndex`, `selectedWallpaperCategory`, `wallpaperFilterType` e `justUnlockedDevMode` viram propriedades comuns do `PageNav`, compartilhadas entre a seção e as subpáginas dela.
- `openSearchResult(p, s)` → traduz pela tabela legada (3.5) e chama `SettingsUi.show(rota)`.

Com isso, portar uma página fica assim: `git mv` do arquivo, troca de imports, `required property NexusState nState` → `required property PageNav nState`, e remoção do `PageBase`/`StackPage` externos. Se o `PageBase` só fornece título, scroll e largura máxima, a seção não precisa dele, porque o card e a `CategoryPage` já fazem isso. **Não renomeie `nState` dentro das páginas nesta fase.** Isso evita centenas de edições e erros.

### 3.4 Componentes comuns
Faça `git mv shell/modules/nexus/common shell/modules/settings/common` e troque `import qs.modules.nexus.common` → `import qs.modules.settings.common` em **todos** os arquivos, inclusive os do editor. `StackPage` e `PageBase` só ficam se ainda forem usados no fim. Se não forem, apague-os na fase 8.

Complete o `SettingRow` com os tipos que faltam, reaproveitando os componentes comuns:
- `text` → campo de texto (o mesmo do `TextFieldRow`), gravado no `editingFinished`.
- `color` → amostra que abre o `ColourPicker`.
- `list` → `ListEditor`.

Atualize `tools/check-features.py` para validar também o `sections.json`: arquivo `component` existe, `category` é válida, `feature` existe e não há `id` duplicado.

### 3.5 Tabela legada `p/s → rota`
Crie `SettingsUi.legacyRoutes` (ou `shell/settings/legacy-routes.json`) com **todas** as combinações da seção 1, por exemplo `"6/7": "bar/workspaces"` e `"3/3": "devices/network/wifi"`. Essa tabela é usada:
- pelo IPC `nexus openPage p s` (mantido como alias, seção 6);
- pelos botões do editor, que hoje chamam `openNexus(p, s)`;
- pela conversão do `SearchIndex.js`.

### 3.6 Busca
- `Settings.searchable()` passa a incluir as seções (título + keywords) e um **índice de textos das seções**, como o `SearchIndex.js` fazia.
- Escreva `tools/gen-settings-index.py`: ele lê `shell/settings/sections.json`, percorre cada `component` e `subpages` da seção, extrai os `Tr.tr("...")` e grava `shell/settings/search-index.json` no formato `{route, t, n}` (`n` = minúsculo e sem acento). Ignore textos com menos de 3 letras e com só `%1`.
- No resultado da busca, clicar abre a rota e destaca a seção, como o `reveal` faz hoje com os settings.

---

## 4. Checklist de portabilidade (preencha ao portar)

Para **cada** arquivo de página do Nexus, faça três coisas:
1. Liste os controles do arquivo: `grep -nE "ToggleRow|SliderRow|SelectRow|StepperRow|TextFieldRow|ListEditor|ColourPicker|ChipRow|DialogRowButton|DialogSelectButton|PopupRow|NavRow|RowButton" <arquivo>`.
2. Para cada controle, decida entre:
   - **(S)** schema: nova entrada no `.json` da feature. Para isso, o valor precisa vir de um store conhecido. Se vier de um serviço que ainda não é store (ex.: `Parallax`, `WallBeat`, `GameMode`, `Notifs`), adicione esse serviço em `Settings.stores` e em `stores` no `check-features.py`;
   - **(C)** fica na seção customizada;
   - **(D)** descartar, porque já existe no schema. Anote qual `id` cobre.
3. Anote numa tabela em `docs/nexus-migration-log.md` (crie o arquivo): `página | controle | decisão | destino`. Esse log é a prova de que nada sumiu. Commite o log junto com cada fase.

Atenção especial:
- Linhas com `Features.on/set("x")` → o toggle da feature já existe em Módulos ou no cabeçalho do `FeatureCard`. Isso é **(D)**.
- `DockPanel` × `dock.json`, `BarWorkspaces` × `bar.json` e `WallpaperAndStyle` × `appearance.json` têm muita sobreposição. Compare chave por chave.
- `End4ClockPage` (1318 linhas): a feature `end4clock` está marcada `obsolete`. Porte assim mesmo, como seção, mas não gaste tempo com estilo.
- Texto ou subtexto que muda conforme o estado (ex.: `DockSettings.showOnHover ? ... : ...`) não cabe no schema estático. Se for importante, mantenha a linha como **(C)** ou use duas descrições.

---

## 5. Fases

Ao terminar cada fase, faça o seguinte:
- Rode `python3 tools/check-features.py`. Precisa sair 0.
- Abra a janela com `qs -c eclipse ipc call config open <rota>` e confira o log do Quickshell, sem erros novos de QML (`ReferenceError`, `TypeError`, `Cannot assign`, `is not a type`). Use a forma de ler o log que já funciona nesta máquina. Se não souber, `qs --help` mostra.
- Se o plugin C++ mudou: `cmake -B build -G Ninja -DENABLE_MODULES="extras;plugin" && cmake --build build`. O `README` cita `tools/test-qml.sh`, mas **esse arquivo não existe no repo**. Não conte com ele.
- Commite.

### Fase 0: preparação
1. `git switch -c nexus-migration`.
2. Crie `docs/nexus-migration-log.md` com a tabela da seção 1 (p/s) e uma coluna "status".
3. Commit: `Start Nexus migration log`.

### Fase 1: infraestrutura (seção 3 inteira)
1. Rotas e pilha de subpáginas no `SettingsUi`, cabeçalho de subpágina e voltar/Esc.
2. `sections.json`, o loader de seções na `CategoryPage` e a validação no `check-features.py`.
3. `PageNav.qml`.
4. `git mv` de `nexus/common` → `settings/common` e troca dos imports (editor incluído). O Nexus antigo precisa continuar abrindo depois disso: atualize também os imports dentro de `nexus/`.
5. `SettingRow`: tipos `text`, `color` e `list`.
6. `legacyRoutes` (deixe as rotas que ainda não existem apontando para a categoria. Elas são preenchidas nas fases seguintes).
7. Busca com seções e `tools/gen-settings-index.py`.
8. `targetScreen` + `MonitorTargetSelector` no app novo.

Pronto quando: uma seção de teste aparece numa categoria, abre e fecha uma subpágina, a busca acha o texto dela e o Nexus antigo continua funcionando. Apague a seção de teste antes do commit.
Commits sugeridos: `Add routes and subpages to Configurações`, `Load custom sections in Configurações`, `Move Nexus row components to settings/common`, `Draw text, colour and list settings`, `Search custom sections`.

### Fase 2: Aparência e Área de trabalho (p0, p2, p1)
- Porte `WallpaperSelect`, `WallpaperCategory`, `ColourSelect` e `PaletteSection` como seções/subpáginas de `appearance`. O seletor de wallpaper do app novo hoje é só uma faixa com "N na pasta". O "Ver todos" deve abrir `appearance/wallpaper/all` (o `WallpaperSelect` portado).
- Tokens (p2) → seção `developerOnly`.
- Área de trabalho (p1) → schema + seções.
- Remova `appearance` e `desktop` de `nexusPages` (a faixa "Abrir no Nexus" some dessas categorias).
Commits: `Move wallpaper and colours into Configurações`, `Move shell tokens into Configurações`, `Move desktop extras into Configurações`.

### Fase 3: Barra e Painéis (p6)
- s2 e s6–s14 → `bar`. s1, s3, s4, s5, s15 e s16 → `panels`.
- `BarComponents` (ordem e visibilidade dos itens) é seção customizada.
- Remova `bar` e `panels` de `nexusPages`.
Commits: `Move bar options into Configurações`, `Move panel options into Configurações`.

### Fase 4: Dispositivos e Mídia (p3, p4, p5, p11)
- Rede, Bluetooth e Telas → `devices`. Áudio → `media`.
- Rede e Bluetooth têm muitas subpáginas e estado (`selectedNetworkSsid`, `selectedBtDevice`...). Use o `PageNav`.
- Telas: o `ConfirmOverlay` (confirmar a resolução com contagem regressiva) precisa ficar por cima da janela de Configurações. Teste se ele aparece e se reverte sozinho.
- Remova `devices` e `media` de `nexusPages`.
Commits: `Move network into Configurações`, `Move Bluetooth into Configurações`, `Move displays into Configurações`, `Move audio into Configurações`.

### Fase 5: Sistema (p7, p8, p9, p10, p12, p13, p14, p15)
- Uma seção por página, nesta ordem dentro de `system`: Apps, Inicialização, Hyprland, Serviços (Notificações, Modo jogo), Plugins, Painel de jogo, Idioma e região, Sobre.
- Arpc, PiP e QuickShare vão para as features `discordrpc`, `pip` e `quickshare`, como seção ou schema.
- O texto em `services/KeyboardLayouts.qml:81` passa a dizer "Gerado por Configurações › Sistema › Idioma e região › Teclado".
- Sobre: mantenha o gesto do modo desenvolvedor e o `AnimatedLogo`.
- Remova `system` de `nexusPages`. A partir daqui, `nexusPages` fica vazio e a faixa "Abrir no Nexus" não aparece mais em nenhum lugar.
Commits: `Move apps and startup into Configurações`, `Move Hyprland pages into Configurações`, `Move services into Configurações`, `Move plugins, game panel, language and about into Configurações`.

### Fase 6: Início e pontos de entrada
1. **Início:** compare `nexus/pages/HomePage.qml` com `settings/HomePage.qml` e traga o que faltar.
2. **Editor (`SidePanel.qml`):** troque `openNexus(p, s)` por `openSection(route)`. Ele incuba o componente da seção ou subpágina da rota (pelo `sections.json`) dentro do `nexusHost` com um `PageNav` local, mantendo o comportamento atual de painel largo (`Editor.panelWide`). Renomeie `nexusHost`/`nexusPage`/`nexusState` para `sectionHost`/`sectionPage`/`sectionNav`. Troque os botões das seções do editor pelas rotas, usando a `legacyRoutes` para converter cada `(p, s)`.
3. **Popout da barra (`bar/popouts/Wrapper.qml`):** o modo destacado `"any"` deixa de embutir o Nexus. Ao destacar, chame `SettingsUi.show(rota)` (appearance → `appearance`, network → `devices/network`, bluetooth → `devices/bluetooth`, audio → `media/audio`) e feche o popout. Remova o `Comp { id: nexus }` e as referências a `nexus.shouldBeActive` em `nonAnimWidth`/`nonAnimHeight`.
4. **`utilities/cards/Toggles.qml`** e **`sidebar/Header.qml`:** `WindowFactory.create()` → `SettingsUi.show("")`, ou a rota mais próxima do botão.
5. **`Shortcuts.qml`:** apague o `CustomShortcut "nexus"`. Mantenha o `IpcHandler target: "nexus"` como **alias de compatibilidade** (scripts antigos): `open()` → `SettingsUi.show("home")`, `openPage(p, s)` → `SettingsUi.show(legacyRoutes[...])` e `close()` → `SettingsUi.close()`. Coloque um comentário de uma linha dizendo que é um alias legado.
6. **Fora do shell:**
   - `hypr-user.lua`: apague o bind `SUPER + SHIFT + I` e troque os comentários que citam o Nexus por "Configurações".
   - Apague `eclipse-nexus.desktop` e crie `eclipse-settings.desktop` (`Name=Configurações`, `Exec=qs -c eclipse ipc call config open home`, mesmas keywords + "nexus"). Atualize `plugins/base/plugin.json` (lista e descrição).
   - `shell.json`: troque `eclipse-nexus` por `eclipse-settings` nos favoritos.
   - `plugins/rgb-wallpaper/plugin.json`: "pelo Nexus" → "pelas Configurações".
   - `launcherconfig.hpp:141`: `{"eclipse","shell","nexus","open"}` → `{"eclipse","shell","config","open"}`. **Antes**, confira na CLI (`cli/`) que `eclipse shell <alvo> <função>` repassa para o IPC (`config open` com argumento de rota). Se a função exigir argumento, use `{"eclipse","shell","config","open","home"}`. Recompile o plugin.
Commits: `Open editor sections from Configurações`, `Open Configurações from bar popouts and toggles`, `Keep the nexus IPC as an alias for Configurações`, `Replace the Nexus launcher entry with Configurações`.

### Fase 7: polimento visual (sem mudar comportamento)
As seções portadas ainda usam o visual de linhas do Nexus (`ConnectedRect` com `cLayer`). Uniformize:
- O espaçamento, os raios e as cores das linhas devem seguir o `SettingRow`/`FeatureCard`: divisor de 1 px, `Tokens.padding.largeIncreased` e card `Tokens.rounding.extraLarge`.
- Os títulos de seção devem usar o mesmo estilo dos títulos de grupo do `FeatureCard`.
- Limite a largura do conteúdo, para as linhas não ficarem esticadas em telas largas.
- Resolva os bugs visuais já conhecidos do app:
  - texto do campo de busca cortado na vertical;
  - sliders de faixa centrada que preenchem a partir da esquerda;
  - switch desligado com visual inconsistente em Mídia;
  - cards vazios em Wallpaper/Mídia.
Commit: `Unify migrated sections with the Configurações look`.

### Fase 8: remover o Nexus
1. `grep -rn "qs.modules.nexus\|WindowFactory\|NexusState\|PageCompRegistry\|PageRegistry\|nexusPages\|openNexus" shell` precisa voltar **vazio** (exceto o alias de IPC, que não importa nada do Nexus).
2. `git rm -r shell/modules/nexus`.
3. Apague `nexusPages`, `openNexus` e a faixa legada da `CategoryPage`. Apague `StackPage`/`PageBase` de `settings/common` se ninguém usar.
4. **Mantenha** `NexusConfig` e `NexusTokens` no C++ (compatibilidade com o `shell.json` do usuário).
5. Atualize o `README.md` onde citar o Nexus.
6. Faça uma rodada completa de verificação (seção 7).
Commit: `Remove Nexus`.

---

## 6. Detalhes que costumam dar errado

- **Ordem de incubação:** o Nexus usa `incubateObject` + `onStatusChanged`. Ao carregar seções por `Loader` com `source`, use `asynchronous: true` só se a página não depender de `Component.onCompleted` síncrono do pai. Se a página piscar vazia, tire o assíncrono.
- **`required property`:** páginas portadas que têm `required property NexusState nState` vão falhar em silêncio se o Loader não passar `nState`. Use `Loader { onLoaded: item.nState = nav }` ou `setSource(url, { nState: nav })`.
- **`targetConfig`** no `PageBase` (`GlobalConfig.forScreen(targetScreen)`): todas as páginas que leem `root.targetConfig` precisam continuar recebendo esse valor depois que o `PageBase` sair. Coloque `targetConfig` no `PageNav`, e troque `root.targetConfig` → `nState.targetConfig` com sed, só nos arquivos portados.
- **Salvar config:** o Nexus chama `GlobalConfig.save()`/`TokenConfig.save()` depois de mudar valores (14 lugares). Mantenha esses saves nas seções. No schema, o `Settings.set` já salva.
- **Um alvo por janela:** o app de Configurações é uma janela única. Diálogos e popups (`BlobPopup`, `DialogRowButton`, `ConfirmOverlay`) precisam ser filhos dessa janela, não de um `PanelWindow`, senão aparecem em outra tela ou atrás.
- **Busca duplicada:** quando um controle vira schema, o texto dele não pode ficar também no índice da seção. Regere o índice depois de cada fase.
- **Traduções:** depois de cada fase, encontre textos sem entrada no `pt_BR.json`. Rode um script rápido que extrai os `Tr.tr("...")` dos arquivos alterados e confere as chaves. Traduza em PT-BR natural, no tom dos textos que já existem.

---

## 7. Verificação final (faça tudo antes do último commit)

1. `python3 tools/check-features.py` → `ERRORS 0`.
2. `python3 tools/gen-settings-index.py` → regenera o índice sem diferença inesperada.
3. `grep -rni "nexus" shell` → só sobra o alias de IPC e chaves de config (`GlobalConfig.nexus`, `Tokens.sizes.nexus`).
4. Pelo IPC, abra cada rota e confira o log após cada uma: `home`, `appearance`, `appearance/wallpaper/all`, `desktop`, `bar`, `panels`, `media`, `media/audio`, `devices`, `devices/network`, `devices/network/all`, `devices/bluetooth`, `devices/displays`, `devices/displays/workspaces`, `system`, `system/hyprland/keybinds`, `system/apps/all`, `system/about` e `modules`.
5. `qs -c eclipse ipc call nexus open` e `qs -c eclipse ipc call nexus openPage 6 7` precisam abrir Configurações, a segunda em Barra › Workspaces.
6. No editor (modo editor do shell), cada botão que antes abria o Nexus precisa abrir a seção certa dentro do painel.
7. No popout da barra (rede/bluetooth/áudio), destacar precisa abrir Configurações na rota certa.
8. Busca em Configurações: "vpn", "keybind" / "atalho", "resolução", "volume", "bluetooth", "idioma", "plugins" e "tokens" (com o modo dev ligado) acham a seção certa.
9. Mude um valor de cada tipo (bool, int, choice, text, color, list), feche e reabra o shell, e confira que o valor persistiu.
10. `docs/nexus-migration-log.md` tem **todas** as linhas marcadas como S, C ou D, com destino.

---

## 8. Relatório final

Ao terminar, escreva no fim de `docs/nexus-migration-log.md` uma seção **"Resultado"** com:
- o que foi feito, fase por fase, com os hashes dos commits;
- o que ficou como seção customizada e o que virou schema (contagens);
- qualquer opção descartada como duplicada e qual `id` a cobre;
- **o que não foi possível testar** e por quê (ex.: Bluetooth sem adaptador, VPN sem servidor);
- os bugs encontrados e não corrigidos, com arquivo:linha.

Não faça push. Deixe a branch `nexus-migration` pronta para o dono revisar.

---

## 9. Condições de parada (só aqui você para)

Pare, escreva o motivo no relatório e deixe o último commit verde nestes casos:
- uma mudança exige alterar API do plugin C++ além da linha do `launcherconfig.hpp`, e você não consegue compilar;
- o shell não sobe depois de uma fase e você não acha a causa depois de reverter o último commit;
- uma página depende de hardware ou serviço ausente **e** portar sem testar arriscaria quebrar o resto. Nesse caso, porte sem testar e anote. Não pule a página.

Qualquer outra dúvida: escolha a opção mais conservadora (manter o comportamento atual do Nexus), anote a decisão no log e continue.
