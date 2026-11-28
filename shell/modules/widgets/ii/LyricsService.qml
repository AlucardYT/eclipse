pragma Singleton

import QtQuick
import Quickshell

// camada Eclipse — escrito à mão. Letras sincronizadas do ii: desligadas nos widgets (as do
// Eclipse ficam no dashboard e na área de trabalho).
Singleton {
    readonly property bool hasSyncedLines: false
    readonly property var syncedLines: []
    readonly property string statusText: ""
    readonly property int currentIndex: -1

    function initiliazeLyrics(): void {
    }
}
