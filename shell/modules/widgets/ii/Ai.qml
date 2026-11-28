pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property bool enabled: true
    readonly property string currentProvider: "claude"
    // os widgets chamam open({surface, focusIntent}): abre a aba IA do painel do assistente
    readonly property QtObject surfaceRouter: QtObject {
        function open(opcoes: var): void {
            GlobalStates.abrirAssistente("ai");
        }
    }
}
