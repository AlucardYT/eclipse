pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    signal recebido(string titulo, string texto, string icone)

    IpcHandler {
        target: "avisos"

        function mostrar(titulo: string, texto: string, icone: string): void {
            root.recebido(titulo, texto, icone);
        }
    }
}
