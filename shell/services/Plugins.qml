pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Plugins do shell que dá pra desligar (quem grava é o Eclipse Central / instalador).
// ~/.config/eclipse/plugins.json = { "desligados": ["end4", ...] }; sem o arquivo, tudo ligado.
// Lido de forma síncrona na criação: plugin desligado nunca chega a ser instanciado.
Singleton {
    id: root

    property list<string> desligados: []

    function ativo(id: string): bool {
        return !root.desligados.includes(id);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/plugins.json`
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.desligados = JSON.parse(text()).desligados ?? [];
            } catch (e) {
                root.desligados = [];
            }
        }
        onLoadFailed: root.desligados = []
    }
}
