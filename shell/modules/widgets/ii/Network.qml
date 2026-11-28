pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property var active: Nmcli.active ? ({ ssid: Nmcli.active.ssid ?? Nmcli.active.name ?? "" }) : null
    readonly property bool wifiEnabled: Nmcli.wifiEnabled ?? false

    function toggleWifi(): void {
        Nmcli.toggleWifi?.();
    }
}
