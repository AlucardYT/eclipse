pragma Singleton

import QtQuick
import Eclipse.I18n
import qs.i18n

QtObject {
    id: root

    readonly property list<var> pages: [
        // Appearance
        // O visual (wallpaper, cores, presets, widgets, barra, dock) mora no editor do Eclipse
        // (modules/editor): estas duas páginas não aparecem mais na lista; o item "Personalizar"
        // abre o editor. As páginas continuam aqui porque o editor mostra elas por dentro.
        {
            label: Tr.tr("Customize"),
            icon: "brush",
            description: Tr.tr("Presets, wallpaper, colors, widgets, bar and dock"),
            category: "appearance",
            editor: "estilo"
        },
        {
            label: Tr.tr("Desktop"),
            icon: "wallpaper",
            description: Tr.tr("Clocks, lyrics, visualizer"),
            category: "appearance",
            editor: "papel",
            oculta: true
        },
        {
            label: Tr.tr("Shell Tokens"),
            icon: "tune",
            description: Tr.tr("Modify interface spacing, rounding, and sizing"),
            category: "appearance",
            developerOnly: true
        },

        // Connectivity
        {
            label: Tr.tr("Network"),
            icon: "wifi",
            description: Tr.tr("Wi-Fi, ethernet, VPN"),
            category: "connectivity"
        },
        {
            label: Tr.tr("Bluetooth"),
            icon: "devices_other",
            description: Tr.tr("Devices, pairing"),
            category: "connectivity",
            noFill: true
        },
        {
            label: Tr.tr("Audio"),
            icon: "volume_up",
            description: Tr.tr("App volumes, sound devices"),
            category: "connectivity"
        },

        // Shell
        {
            label: Tr.tr("Panels"),
            icon: "dock_to_bottom",
            description: Tr.tr("Dashboard, taskbar, launcher, sidebar"),
            category: "shell"
        },
        {
            label: Tr.tr("Apps"),
            icon: "apps",
            description: Tr.tr("Default apps, favorites, hidden apps"),
            category: "shell"
        },
        {
            label: Tr.tr("Startup"),
            icon: "rocket_launch",
            description: Tr.tr("Startup apps, intro, lock screen"),
            category: "shell"
        },
        {
            label: Tr.tr("Hyprland"),
            icon: "layers",
            description: Tr.tr("Variables, keybinds, user config"),
            category: "shell"
        },
        {
            label: Tr.tr("Services"),
            icon: "build",
            description: Tr.tr("Notifications, game mode, PiP, Quick Share"),
            category: "shell"
        },

        // Sistema
        {
            label: Tr.tr("Displays"),
            icon: "desktop_windows",
            description: Tr.tr("Position, scale, resolution, workspaces"),
            category: "appearance",
            after: 0 // na lista aparece logo abaixo de "Personalizar" (o índice fica no fim)
        },
        {
            label: Tr.tr("Plugins"),
            icon: "extension",
            description: Tr.tr("Tailscale, terminal fetch, RGB"),
            category: "system"
        },
        {
            label: Tr.tr("Game panel"),
            icon: "sports_esports",
            description: Tr.tr("Super + G, controller, pinned windows"),
            category: "system"
        },
        {
            label: Tr.tr("Language & region"),
            icon: "globe",
            description: Tr.tr("Language, weather location, units"),
            category: "system"
        },

        // About
        {
            label: Tr.tr("About"),
            icon: "info",
            description: Tr.tr("System information, credits"),
            category: "about"
        },

        // Início: o visual e atalhos (índice 16, aparece no topo da lista)
        {
            label: Tr.tr("Home"),
            icon: "home",
            description: Tr.tr("Look, quick toggles and shortcuts"),
            category: "home",
            primeiro: true
        }
    ]
}
