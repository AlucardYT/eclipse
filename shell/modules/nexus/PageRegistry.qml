pragma Singleton

import QtQuick
import Caelestia.I18n
import qs.i18n

QtObject {
    id: root

    readonly property list<var> pages: [
        // Appearance
        {
            label: Tr.tr("Wallpaper e estilo"),
            icon: "palette",
            description: Tr.tr("Wallpaper, fontes, cores"),
            category: "appearance"
        },
        {
            label: Tr.tr("Área de trabalho"),
            icon: "wallpaper",
            description: Tr.tr("Relógios, letras, visualizador"),
            category: "appearance"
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
            after: 1 // na lista aparece logo abaixo de "Área de trabalho" (o índice fica no fim)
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
    ]
}
