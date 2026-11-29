pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
Singleton {
    readonly property var adaptador: Bluetooth.defaultAdapter
    readonly property bool available: !!adaptador
    readonly property bool enabled: adaptador?.enabled ?? false
    readonly property var connectedDevices: (Bluetooth.devices?.values ?? []).filter(d => d.connected)
    readonly property bool connected: connectedDevices.length > 0
    readonly property var firstActiveDevice: connectedDevices[0] ?? null

    function toggle(): void {
        if (adaptador)
            adaptador.enabled = !adaptador.enabled;
    }
}
