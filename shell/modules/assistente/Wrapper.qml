pragma ComponentBehavior: Bound

import QtQuick
import Eclipse
import Eclipse.Config
import qs.components

// Painel do assistente (estilo ii): desliza do lado da barra com as abas
// Inteligência, Tradutor, Mídia e Telefone. Abre com Super+A (eclipse:assistant).
Item {
    id: root

    required property ScreenState screenState

    readonly property bool shouldBeActive: screenState.assistant
    property real offsetScale: shouldBeActive ? 0 : 1

    visible: offsetScale < 0.999
    property real slideAmount: (-implicitWidth - Config.border.thickness - Tokens.spacing.medium) * offsetScale
    anchors.leftMargin: slideAmount
    anchors.rightMargin: slideAmount
    implicitWidth: Tokens.sizes.sidebar.width
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    // a IA continua respondendo com o painel fechado
    property bool isStreaming: false

    Loader {
        id: content

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium

        active: root.shouldBeActive || root.visible || root.isStreaming

        sourceComponent: Content {
            screenState: root.screenState
            onAiStreamingChanged: root.isStreaming = aiStreaming
        }
    }
}
