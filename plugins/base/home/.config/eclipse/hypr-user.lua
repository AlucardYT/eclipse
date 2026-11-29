hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "intl",
    },
})
pcall(require, "hypr-teclado")

hl.curve("expressiveFastSpatial", { type = "bezier", points = { { 0.42, 1.67 }, { 0.21, 0.90 } } })
hl.curve("expressiveSlowSpatial", { type = "bezier", points = { { 0.39, 1.29 }, { 0.35, 0.98 } } })
hl.curve("expressiveDefaultSpatial", { type = "bezier", points = { { 0.38, 1.21 }, { 0.22, 1.00 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("standardDecel", { type = "bezier", points = { { 0, 0 }, { 0, 1 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("menu_accel", { type = "bezier", points = { { 0.52, 0.03 }, { 0.72, 0.08 } } })
hl.curve("stall", { type = "bezier", points = { { 1, -0.1 }, { 0.7, 0.85 } } })

hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "emphasizedDecel", style = "popin 80%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 3, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedDecel", style = "popin 90%" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 2, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "emphasizedDecel", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "emphasizedDecel" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2.7, bezier = "emphasizedDecel", style = "popin 93%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 2.4, bezier = "menu_accel", style = "popin 94%" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 0.5, bezier = "menu_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2.7, bezier = "stall" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 2.8, bezier = "emphasizedDecel", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.2, bezier = "emphasizedAccel", style = "slidevert" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 3, bezier = "standardDecel" })

hl.layer_rule({ match = { namespace = "quickshell:background" }, no_anim = true })

hl.bind("SUPER + Slash", hl.dsp.global("eclipse:cheatsheet"), { description = "Shell: Mostrar atalhos e comandos" })
hl.bind("SUPER + semicolon", hl.dsp.global("eclipse:cheatsheet"))
hl.bind("SUPER + CTRL + Slash", hl.dsp.global("eclipse:tecladoVirtual"), { description = "Shell: Teclado virtual" })
hl.bind("SUPER + CTRL + semicolon", hl.dsp.global("eclipse:tecladoVirtual"))

hl.bind("SUPER + TAB", hl.dsp.global("eclipse:overview"), { description = "Shell: Visão das workspaces" })

hl.bind("SUPER + CTRL + Q", hl.dsp.exec_cmd("hyprctl kill"), { description = "Janelas: Forçar encerramento (clicar na janela)" })


hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE && systemctl --user start hyprland-session.target")
end)

hl.config({ misc = { vrr = 2 } })

for _, class in ipairs({ "org.vinegarhq.Sober", "^[Mm]inecraft.*" }) do
    hl.window_rule({ match = { class = class }, opaque = true, immediate = true, idle_inhibit = "always" })
end

hl.window_rule({
    match = { class = "^steam_proton$", title = "^SHADOW OF THE COLOSSUS" },
    fullscreen = true, opaque = true, immediate = true, idle_inhibit = "always",
})

hl.window_rule({ match = { class = "foot-fetch" }, float = true, center = true })
hl.bind("CTRL + SUPER + T", hl.dsp.exec_cmd("foot --app-id=foot-fetch --window-size-pixels=925x530"),
    { description = "Apps: Terminal flutuante (tamanho do fetch)" })

hl.bind("SUPER + I", hl.dsp.global("eclipse:nexus"), { description = "Shell: Abrir Nexus (configurações)" })

hl.bind("Print", hl.dsp.global("eclipse:screenshotFreeze"), { description = "Utilitários: Captura de tela (escolher modo)" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("eclipse screenshot"), { description = "Utilitários: Tela inteira direto" })

hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd("eclipse record -s"), { description = "Utilitários: Gravar tela com som" })

hl.bind("SUPER + Period", hl.dsp.global("eclipse:emojiKeyboard"), { description = "Shell: Teclado de emojis" })

hl.bind("SUPER + G", hl.dsp.global("eclipse:painel"), { description = "Shell: Painel de jogo" })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, blur = true })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, ignore_alpha = 0.7 })
hl.layer_rule({ match = { namespace = "eclipse-painel" }, animation = "fade" })

hl.window_rule({
    match = { class = "^(io\\.github\\.cryoscreen\\.Linux|io\\.github\\.aulaf75\\.Linux|io\\.github\\.attackshark\\.X11)$", fullscreen = false },
    opacity = "0.85 override",
})

hl.window_rule({
    match = { class = "^io\\.github\\.alucky\\.Elo$", title = "^Tela do celular$" },
    float = true, center = true, opaque = true, no_blur = true, opacity = "1.0 override",
})

hl.config({
    render = {
        new_render_scheduling = true,
        direct_scanout        = 2,
    },
})

hl.window_rule({ match = { title = "Picture(-| )in(-| )[Pp]icture" }, opaque = true, no_blur = true, no_shadow = true })
hl.window_rule({
    match = { class = "^(mpv|vlc|io\\.github\\.celluloid_player\\.Celluloid|org\\.gnome\\.Totem|com\\.github\\.rafostar\\.Clapper|org\\.kde\\.haruna)$" },
    opaque = true, no_blur = true,
})
hl.window_rule({ match = { tag = "game" }, no_shadow = true })
for _, class in ipairs({ "org.vinegarhq.Sober", "^[Mm]inecraft.*" }) do
    hl.window_rule({ match = { class = class }, no_shadow = true })
end
hl.layer_rule({ match = { namespace = "linux-wallpaperengine" }, order = 10 })
hl.layer_rule({ match = { namespace = "linux-wallpaperengine" }, no_anim = true })

pcall(require, "hypr-telas")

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

pcall(require, "hypr-avisos")

hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd("eclipse-wallpapers"), { description = "Apps: Eclipse Wallpapers" })
