import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services

Surface {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false
    readonly property string monitorName: widgetInstance?.monitor ?? ""
    readonly property var tela: Quickshell.screens.find(s => s.name === monitorName) ?? Quickshell.screens[0]
    readonly property ScreenState screenState: ShellState.forScreen(tela)
    readonly property bool ativo: !paused

    readonly property bool semFundo: !isPreview && widgetInstance?.opcoes?.aparencia?.fundo === "nenhum"

    color: semFundo ? "transparent" : Colours.tPalette.m3surface
    rim: false
    radius: Tokens.rounding.extraLarge
}
