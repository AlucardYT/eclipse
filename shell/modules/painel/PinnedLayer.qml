import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components.containers

// Janela fixada com o painel fechado: camada pequena (só do tamanho da janela), sem foco
// e com máscara vazia, então o clique passa direto para o jogo.
StyledWindow {
    id: layer

    required property string winId

    name: "painel-pin"
    screen: Quickshell.screens.find(s => s.name === Painel.screenName) ?? Quickshell.screens[0]
    anchors.top: true
    anchors.left: true
    // folga em volta para a sombra
    margins.left: Math.max(0, frame.homeX - 16)
    margins.top: Math.max(0, frame.homeY - 16)
    implicitWidth: frame.width + 32
    implicitHeight: frame.height + 32
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    WinFrame {
        id: frame

        x: frame.homeX - layer.margins.left
        y: frame.homeY - layer.margins.top
        winId: layer.winId
        pinnedView: true
        areaWidth: layer.screen.width
        areaHeight: layer.screen.height
    }
}
