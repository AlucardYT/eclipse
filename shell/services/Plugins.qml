pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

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
