-- Teclado US Internacional com teclas mortas
hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "intl",
    },
})
-- Layouts escolhidos no Nexus › Idioma e região › Teclado (substituem o de cima)
pcall(require, "hypr-teclado")

------------------------------------------------------------
-- Coisas trazidas do end-4/dots-hyprland
------------------------------------------------------------

-- Animações (substituem as do Caelestia; carregam depois de hyprland/animations.lua)
hl.curve("expressiveFastSpatial", { type = "bezier", points = { { 0.42, 1.67 }, { 0.21, 0.90 } } })
hl.curve("expressiveSlowSpatial", { type = "bezier", points = { { 0.39, 1.29 }, { 0.35, 0.98 } } })
hl.curve("expressiveDefaultSpatial", { type = "bezier", points = { { 0.38, 1.21 }, { 0.22, 1.00 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("standardDecel", { type = "bezier", points = { { 0, 0 }, { 0, 1 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("menu_accel", { type = "bezier", points = { { 0.52, 0.03 }, { 0.72, 0.08 } } })
hl.curve("stall", { type = "bezier", points = { { 1, -0.1 }, { 0.7, 0.85 } } })

-- Janelas
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "emphasizedDecel", style = "popin 80%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 3, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedDecel", style = "popin 90%" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "emphasizedDecel" })
-- Layers
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.7, bezier = "emphasizedDecel", style = "popin 93%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.4, bezier = "menu_accel", style = "popin 94%" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 0.5, bezier = "menu_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2.7, bezier = "stall" })
-- Workspaces
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 2.8, bezier = "emphasizedDecel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.2, bezier = "emphasizedAccel", style = "slidevert" })
-- Zoom
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 3, bezier = "standardDecel" })

-- Relógio do end-4 (portado pro Caelestia: modules/end4)
hl.layer_rule({ match = { namespace = "quickshell:background" }, no_anim = true })

hl.bind("SUPER + Slash", hl.dsp.global("eclipse:cheatsheet"), { description = "Shell: Mostrar atalhos e comandos" })
-- No ABNT2 a tecla onde fica o / do teclado americano é o ;  (sem descrição pra não repetir no cheatsheet)
hl.bind("SUPER + semicolon", hl.dsp.global("eclipse:cheatsheet"))
hl.bind("SUPER + CTRL + Slash", hl.dsp.global("eclipse:tecladoVirtual"), { description = "Shell: Teclado virtual" })
hl.bind("SUPER + CTRL + semicolon", hl.dsp.global("eclipse:tecladoVirtual"))

-- Visão das workspaces em tela cheia (portada do op-caelestia-shell)
hl.bind("SUPER + TAB", hl.dsp.global("eclipse:overview"), { description = "Shell: Visão das workspaces" })

-- Modo forçar encerramento (do end-4): clica na janela pra matar, Esc cancela
hl.bind("SUPER + CTRL + Q", hl.dsp.exec_cmd("hyprctl kill"), { description = "Janelas: Forçar encerramento (clicar na janela)" })


hl.on("hyprland.start", function()
    -- graphical-session.target fica de pé enquanto o Hyprland roda (Hermes, Elo e outros
    -- serviços PartOf dele caíam ~10 s após o login)
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE && systemctl --user start hyprland-session.target")
end)

------------------------------------------------------------
-- Jogos
------------------------------------------------------------

-- FreeSync só em tela cheia: jogos mais fluidos, sem piscar no desktop
hl.config({ misc = { vrr = 2 } })

-- Mesmo tratamento dos jogos da Steam (opaco, sem descanso de tela) para o
-- Roblox (Sober) e o Minecraft (Prism Launcher)
for _, class in ipairs({ "org.vinegarhq.Sober", "^[Mm]inecraft.*" }) do
    hl.window_rule({ match = { class = class }, opaque = true, immediate = true, idle_inhibit = "always" })
end

-- Shadow of the Colossus (port PC via Proton): o jogo abre em tela cheia direto; sem isso o
-- Hyprland encaixa a janela lado a lado e o redimensionamento derruba o frame gen (lsfg-vk).
-- Título do jogo em maiúsculas; o launcher ("Shadow of the Colossus — port nativo") fica de fora.
hl.window_rule({
    match = { class = "^steam_proton$", title = "^SHADOW OF THE COLOSSUS" },
    fullscreen = true, opaque = true, immediate = true, idle_inhibit = "always",
})

------------------------------------------------------------
-- Terminal flutuante do tamanho do fetch (925x530, medido do foot na ws 3)
------------------------------------------------------------
hl.window_rule({ match = { class = "foot-fetch" }, float = true, center = true })
hl.bind("CTRL + SUPER + T", hl.dsp.exec_cmd("foot --app-id=foot-fetch --window-size-pixels=925x530"),
    { description = "Apps: Terminal flutuante (tamanho do fetch)" })

-- Nexus (configurações do Caelestia)
hl.bind("SUPER + I", hl.dsp.global("eclipse:nexus"), { description = "Shell: Abrir Nexus (configurações)" })
hl.bind("SUPER + comma", hl.dsp.global("eclipse:settings"), { description = "Shell: Abrir Configurações" })

-- Print abre a captura com a barra de modos (região, janela, círculo, tela inteira);
-- Shift + Print tira a tela inteira direto, sem barra
hl.bind("Print", hl.dsp.global("eclipse:screenshotFreeze"), { description = "Utilitários: Captura de tela (escolher modo)" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("eclipse screenshot"), { description = "Utilitários: Tela inteira direto" })

-- Selecionar uma área e copiar o texto dela (OCR, português + inglês)
hl.bind("SUPER + SHIFT + T", hl.dsp.global("eclipse:copiarTexto"), { description = "Utilitários: Copiar texto de uma área da tela" })

-- Gravação simples já sai com o áudio do sistema
hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd("eclipse record -s"), { description = "Utilitários: Gravar tela com som" })

-- Teclado de emojis (grade com abas, igual celular/Win+.): abre e fecha no mesmo atalho
hl.bind("SUPER + Period", hl.dsp.global("eclipse:emojiKeyboard"), { description = "Shell: Teclado de emojis" })

-- Painel de jogo (estilo Win+G; modules/painel): Super+G abre/fecha, Guide do controle pelo painel-daemon.
-- Vidro com blur só nos cartões (o escurecimento fica abaixo do ignore_alpha); vale também para as janelas fixadas.
hl.bind("SUPER + G", hl.dsp.global("eclipse:painel"), { description = "Shell: Painel de jogo" })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, blur = true })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, animation = "fade" })

-- Nossos apps GTK (Cryoscreen, AULA F75, Attack Shark): vidro fosco igual ao Dolphin;
-- o blur em si é pedido pelo próprio app (backdrop-filter no CSS da janela).
-- O Elo cuida da translucidez sozinho (fundo do WebKit transparente).
hl.window_rule({
    match = { class = "^(io\\.github\\.cryoscreen\\.Linux|io\\.github\\.aulaf75\\.Linux|io\\.github\\.attackshark\\.X11)$", fullscreen = false },
    opacity = "0.85 override",
})

-- Elo: janela do espelhamento do celular sempre 100% opaca, sem blur e no centro
hl.window_rule({
    match = { class = "^io\\.github\\.alucky\\.Elo$", title = "^Tela do celular$" },
    float = true, center = true, opaque = true, no_blur = true, opacity = "1.0 override",
})

------------------------------------------------------------
-- Desempenho
------------------------------------------------------------

hl.config({
    render = {
        new_render_scheduling = true, -- triple buffering quando a GPU tá ocupada: menos frame perdido
        direct_scanout        = 2,    -- jogos em tela cheia pulam a composição
    },
})

-- Vídeo não precisa de vidro (2026-11-10): picture-in-picture e players ficam opacos,
-- sem blur e sem sombra. Com 0.8 de opacidade o fundo aparecia através do vídeo e o
-- Hyprland misturava as camadas a cada quadro dele.
hl.window_rule({ match = { title = "Picture(-| )in(-| )[Pp]icture" }, opaque = true, no_blur = true, no_shadow = true })
hl.window_rule({
    match = { class = "^(mpv|vlc|io\\.github\\.celluloid_player\\.Celluloid|org\\.gnome\\.Totem|com\\.github\\.rafostar\\.Clapper|org\\.kde\\.haruna)$" },
    opaque = true, no_blur = true,
})
-- Jogos (tag game, Sober, Minecraft) já são opacos; sem sombra (as animações ficam)
hl.window_rule({ match = { tag = "game" }, no_shadow = true })
for _, class in ipairs({ "org.vinegarhq.Sober", "^[Mm]inecraft.*" }) do
    hl.window_rule({ match = { class = class }, no_shadow = true })
end
-- Wallpaper Engine sempre abaixo da janela de fundo do Caelestia (mesma camada; order MAIOR = mais embaixo):
-- assim o shell cobre a troca de wallpaper com a captura da cena enquanto o WE sobe.
hl.layer_rule({ match = { namespace = "linux-wallpaperengine" }, order = 10 })
hl.layer_rule({ match = { namespace = "linux-wallpaperengine" }, no_anim = true })

-- Telas (Nexus › Telas): monitores e regras de workspace, gerado em hypr-telas.lua
pcall(require, "hypr-telas")

-- Travar atalhos: Super+Alt+F1 desliga todos os atalhos do Hyprland/Caelestia (as teclas
-- vão direto pro app em foco, ex.: VM ou jogo). Super+Alt+F1 de novo destrava.
hl.define_submap("travado", function()
    hl.bind("SUPER + ALT + F1", function()
        hl.dispatch(hl.dsp.submap("reset"))
        hl.exec_cmd("notify-send -a Atalhos -i input-keyboard 'Atalhos destravados' 'Os atalhos do Caelestia voltaram'")
    end, { description = "Destravar atalhos" })
end)
hl.bind("SUPER + ALT + F1", function()
    hl.dispatch(hl.dsp.submap("travado"))
    hl.exec_cmd("notify-send -a Atalhos -i input-keyboard 'Atalhos travados' 'Super+Alt+F1 para destravar'")
end, { description = "Utilitários: Travar/destravar atalhos (teclas vão pro app, ex.: VM)" })

-- Avisos remotos (eclipse-avisos)
pcall(require, "hypr-avisos")

-- Eclipse Wallpapers (biblioteca, Oficina, Wallhaven, Konachan, conversor): abre, ou foca se já estiver aberto
hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("eclipse-wallpapers"), { description = "Apps: Eclipse Wallpapers" })

-- Editor do visual (modules/editor): presets, wallpaper, widgets, barra e dock
hl.bind("SUPER + ALT + W", hl.dsp.exec_cmd("qs -c eclipse ipc call editor alternar"), { description = "Shell: Editor do visual (presets, wallpaper, widgets, barra, dock)" })
hl.layer_rule({ match = { namespace = "eclipse-editor" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "eclipse-widgets" }, animation = "fade" })


-- sem HDR automático: app em tela cheia (mpv etc.) não troca o monitor para HDR (o LG não tem PQ)
hl.config({ render = { cm_auto_hdr = 0 } })
