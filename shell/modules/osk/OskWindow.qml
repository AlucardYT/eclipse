pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services

// Janela do teclado virtual: camada Overlay (aparece até por cima de jogo em tela cheia),
// sem pegar o foco do teclado. Só existe enquanto aberto ou animando o fechamento.
Scope {
    id: scope

    property bool alive: Osk.open

    Connections {
        target: Osk

        function onOpenChanged(): void {
            if (Osk.open)
                scope.alive = true;
            else
                closeTimer.restart();
        }
    }

    Timer {
        id: closeTimer

        interval: 450
        onTriggered: scope.alive = Osk.open
    }

    LazyLoader {
        active: scope.alive

        StyledWindow {
            id: win

            name: "osk"
            screen: Quickshell.screens.find(s => s.name === Osk.screenName) ?? Quickshell.screens[0]
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            WlrLayershell.exclusionMode: Osk.pinned ? ExclusionMode.Normal : ExclusionMode.Ignore
            exclusiveZone: Osk.pinned ? keyboard.implicitHeight + Tokens.padding.large : 0

            // posição livre: o analógico direito muda Osk.offsetX/Y (presa dentro da tela)
            readonly property real maxX: Math.max(0, (screen.width - implicitWidth) / 2)
            readonly property real maxY: Math.max(0, screen.height - implicitHeight - Tokens.padding.large * 2)

            anchors.bottom: true
            anchors.left: true
            margins.left: maxX + Math.max(-maxX, Math.min(maxX, Osk.offsetX))
            margins.bottom: Tokens.padding.large + Math.max(0, Math.min(maxY, Osk.offsetY))
            implicitWidth: keyboard.implicitWidth + 40
            implicitHeight: keyboard.implicitHeight + 30

            property real progress: 0

            Component.onCompleted: progress = Qt.binding(() => Osk.open ? 1 : 0)

            Behavior on progress {
                Anim {
                    type: Anim.DefaultSpatial
                }
            }

            mask: Region {
                item: keyboard
            }

            Keyboard {
                id: keyboard

                anchors.horizontalCenter: parent.horizontalCenter
                y: 20 + (1 - win.progress) * (implicitHeight + 40)
                opacity: win.progress
                scale: 0.96 + 0.04 * win.progress
            }
        }
    }
}
