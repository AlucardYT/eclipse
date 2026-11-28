pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property bool available: UPower.displayDevice?.isLaptopBattery ?? false
    readonly property real percentage: UPower.displayDevice?.percentage ?? 0
    readonly property bool isCharging: UPower.displayDevice?.state === UPowerDeviceState.Charging
    readonly property bool isPluggedIn: !UPower.onBattery
    readonly property real timeToFull: UPower.displayDevice?.timeToFull ?? 0
    readonly property real timeToEmpty: UPower.displayDevice?.timeToEmpty ?? 0
}
