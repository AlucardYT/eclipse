import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components.containers
import qs.services

StyledWindow {
    id: win

    name: "mira"
    screen: Quickshell.screens.find(s => s.name === Hypr.focusedMonitor?.name) ?? Quickshell.screens[0]
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: shape.implicitWidth + 4
    implicitHeight: shape.implicitHeight + 4
    mask: Region {}

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    CrosshairShape {
        id: shape

        anchors.centerIn: parent
        cfg: GamePanelConfig.crosshair
    }
}
