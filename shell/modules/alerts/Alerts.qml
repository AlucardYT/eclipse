pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    signal received(string titulo, string texto, string icone)

    IpcHandler {
        target: "avisos"

        function mostrar(titulo: string, texto: string, icone: string): void {
            root.received(titulo, texto, icone);
        }
    }
}
