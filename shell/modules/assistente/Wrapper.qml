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

    // Com a barra à esquerda o painel nasce na borda da tela e empurra a barra pra frente
    readonly property bool pushesBar: Config.bar.position === "left"

    Binding {
        target: root.screenState
        property: "assistantShift"
        value: root.pushesBar ? root.implicitWidth * (1 - root.offsetScale) : 0
    }

    // a IA continua respondendo com o painel fechado
    property bool isStreaming: false
    property bool loadedOnce: false

    onShouldBeActiveChanged: if (shouldBeActive) loadedOnce = true

    Loader {
        id: content

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium

        active: root.shouldBeActive || root.visible || root.isStreaming || root.loadedOnce

        sourceComponent: Content {
            screenState: root.screenState
            onAiStreamingChanged: root.isStreaming = aiStreaming
        }
    }
}
