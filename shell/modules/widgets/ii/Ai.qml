pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    readonly property bool enabled: true
    readonly property string currentProvider: "claude"
    readonly property QtObject surfaceRouter: QtObject {
        function open(opcoes: var): void {
            GlobalStates.abrirAssistente("ai");
        }
    }
}
