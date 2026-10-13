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
            label: qsTr("Elementos do plano de fundo"),
            icon: "wallpaper",
            description: qsTr("Relógio, letras, visualizador, relógio end-4"),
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
        // TODO
        // {
        //     label: Tr.tr("Tela"),
        //     icon: "monitor",
        //     description: Tr.tr("Configuração de saída"),
        //     category: "connectivity"
        // },
        {
            label: Tr.tr("Rede"),
            icon: "wifi",
            description: Tr.tr("Wi-Fi, cabo, VPN"),
            category: "connectivity"
        },
        {
            label: Tr.tr("Dispositivos conectados"),
            icon: "devices_other",
            description: Tr.tr("Bluetooth, pareamento"),
            category: "connectivity",
            noFill: true
        },
        {
            label: Tr.tr("Áudio"),
            icon: "volume_up",
            description: Tr.tr("Volume por app, dispositivos de som"),
            category: "connectivity"
        },

        // System
        {
            label: Tr.tr("Atualizações"),
            icon: "update",
            description: Tr.tr("Atualizações do sistema"),
            category: "system"
        },
        {
            label: Tr.tr("Plugins"),
            icon: "extension",
            description: Tr.tr("Gerenciar plugins"),
            category: "system"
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
            description: qsTr("Configuração do gerenciador de janelas"),
            category: "shell"
        },
        {
            label: qsTr("Serviços"),
            icon: "build",
            description: Tr.tr("Intervalos de atualização, fonte das letras"),
            category: "shell"
        },
        {
            label: Tr.tr("Idioma e região"),
            icon: "globe",
            description: Tr.tr("Idioma, local do clima, unidades"),
            category: "shell"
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
