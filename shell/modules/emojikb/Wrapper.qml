pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components

// Gaveta do teclado de emojis: sai do meio da borda de baixo, igual ao launcher
Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    readonly property bool shouldBeActive: EmojiKb.open && EmojiKb.screenName === screen.name
    property real offsetScale: shouldBeActive ? 0 : 1

    clip: Config.bar.position === "bottom"
    visible: offsetScale < 1
    anchors.bottomMargin: (Config.bar.position === "bottom" ? 0 : -implicitHeight - 5) * offsetScale
    height: Config.bar.position === "bottom" ? implicitHeight * (1 - offsetScale) : implicitHeight
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    // Abrir o launcher fecha o teclado (os dois ocupam o mesmo lugar)
    Connections {
        target: root.screenState

        function onLauncherChanged(): void {
            if (root.screenState.launcher && root.shouldBeActive)
                EmojiKb.open = false;
        }
    }

    // Sempre montado: criar os 2 mil emojis na hora de abrir travava a animação
    Content {
        id: content

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
