pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Avisos remotos: o eclipse-avisos chama `ipc call avisos mostrar <título> <texto> <ícone>`
// e a ilha do topo (modules/musicisland) desce com o aviso.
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
