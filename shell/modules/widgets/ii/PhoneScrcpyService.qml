pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
Singleton {
    readonly property bool available: Elo.connected
    readonly property bool mirrorRunning: Elo.mirroring
    readonly property bool mirrorLaunching: false

    function openMirrorWindow(): void {
        Elo.mirror();
    }
    function focusMirror(): void {
        Elo.mirror();
    }
    function stopMirroring(): void {
        if (Elo.mirroring)
            Elo.mirror();
    }
}
