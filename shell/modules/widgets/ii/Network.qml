pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
Singleton {
    readonly property var active: Nmcli.active ? ({ ssid: Nmcli.active.ssid ?? Nmcli.active.name ?? "" }) : null
    readonly property bool wifiEnabled: Nmcli.wifiEnabled ?? false

    function toggleWifi(): void {
        Nmcli.toggleWifi?.();
    }
}
