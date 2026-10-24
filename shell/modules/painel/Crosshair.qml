import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components.containers
import qs.services

// Mira no meio da tela: camada pequena sem âncoras (o layer-shell centraliza), sem foco e com
// máscara vazia, então nunca pega clique. Só existe com a mira ligada.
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
        cfg: PainelConfig.mira
    }
}
