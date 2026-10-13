pragma Singleton

import QtQuick
import Caelestia.I18n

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
            label: qsTr("Área de trabalho"),
            icon: "wallpaper",
            description: qsTr("Relógios, letras, visualizador"),
            category: "appearance"
        },
        {
            label: qsTr("Tokens do shell"),
            icon: "tune",
            description: qsTr("Altere espaçamentos, arredondamento e tamanhos da interface"),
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
            label: qsTr("Inicialização"),
            icon: "rocket_launch",
            description: qsTr("Apps ao iniciar, intro, tela de bloqueio"),
            category: "shell"
        },
        {
            label: qsTr("Hyprland"),
            icon: "layers",
            description: qsTr("Variáveis, atalhos, config do usuário"),
            category: "shell"
        },
        {
            label: qsTr("Serviços"),
            icon: "build",
            description: qsTr("Notificações, modo jogo, PiP, Quick Share"),
            category: "shell"
        },

        // Sistema
        {
            label: qsTr("Extras"),
            icon: "extension",
            description: qsTr("Fetch do terminal, RGB"),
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
