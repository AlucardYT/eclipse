pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property bool hasSyncedLines: false
    readonly property var syncedLines: []
    readonly property string statusText: ""
    readonly property int currentIndex: -1

    function initiliazeLyrics(): void {
    }
}
