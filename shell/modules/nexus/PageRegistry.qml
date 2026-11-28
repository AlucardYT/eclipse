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
            label: Tr.tr("Personalizar"),
            icon: "brush",
            description: Tr.tr("Presets, wallpaper, cores, widgets, barra e dock"),
            category: "appearance",
            editor: "estilo"
        },
        {
            label: Tr.tr("Área de trabalho"),
            icon: "wallpaper",
            description: Tr.tr("Relógios, letras, visualizador"),
            category: "appearance",
            editor: "papel",
            oculta: true
        },
        {
            label: Tr.tr("Tokens do shell"),
            icon: "tune",
            description: Tr.tr("Altere espaçamentos, arredondamento e tamanhos da interface"),
            category: "appearance",
            developerOnly: true
        },

        // Connectivity
        {
            label: Tr.tr("Rede"),
            icon: "wifi",
            description: Tr.tr("Wi-Fi, cabo, VPN"),
            category: "connectivity"
        },
        {
            label: Tr.tr("Bluetooth"),
            icon: "devices_other",
            description: Tr.tr("Dispositivos, pareamento"),
            category: "connectivity",
            noFill: true
        },
        {
            label: Tr.tr("Áudio"),
            icon: "volume_up",
            description: Tr.tr("Volume por app, dispositivos de som"),
            category: "connectivity"
        },

        // Shell
        {
            label: Tr.tr("Painéis"),
            icon: "dock_to_bottom",
            description: Tr.tr("Painel, barra de tarefas, launcher, barra lateral"),
            category: "shell"
        },
        {
            label: Tr.tr("Apps"),
            icon: "apps",
            description: Tr.tr("Apps padrão, favoritos, apps ocultos"),
            category: "shell"
        },
        {
            label: Tr.tr("Inicialização"),
            icon: "rocket_launch",
            description: Tr.tr("Apps ao iniciar, intro, tela de bloqueio"),
            category: "shell"
        },
        {
            label: Tr.tr("Hyprland"),
            icon: "layers",
            description: Tr.tr("Variáveis, atalhos, config do usuário"),
            category: "shell"
        },
        {
            label: Tr.tr("Serviços"),
            icon: "build",
            description: Tr.tr("Notificações, modo jogo, PiP, Quick Share"),
            category: "shell"
        },

        // Sistema
        {
            label: Tr.tr("Telas"),
            icon: "desktop_windows",
            description: Tr.tr("Posição, escala, resolução, workspaces"),
            category: "appearance",
            after: 0 // na lista aparece logo abaixo de "Personalizar" (o índice fica no fim)
        },
        {
            label: Tr.tr("Plugins"),
            icon: "extension",
            description: Tr.tr("Tailscale, fetch do terminal, RGB"),
            category: "system"
        },
        {
            label: Tr.tr("Painel de jogo"),
            icon: "sports_esports",
            description: Tr.tr("Super + G, controle, janelas fixadas"),
            category: "system"
        },
        {
            label: Tr.tr("Idioma e região"),
            icon: "globe",
            description: Tr.tr("Idioma, local do clima, unidades"),
            category: "system"
        },

        // About
        {
            label: Tr.tr("Sobre"),
            icon: "info",
            description: Tr.tr("Informações do sistema, créditos"),
            category: "about"
        },

        // Início: o visual e atalhos (índice 16, aparece no topo da lista)
        {
            label: Tr.tr("Início"),
            icon: "home",
            description: Tr.tr("Visual, botões rápidos e atalhos"),
            category: "home",
            primeiro: true
        }
    ]
}
