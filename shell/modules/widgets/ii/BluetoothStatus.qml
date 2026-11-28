pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Este PC não tem Bluetooth hoje; os widgets mostram "desligado" sem quebrar.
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
