pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.i18n

// "Manter estas configurações de tela?" em cima de tudo, em todas as telas, depois de Aplicar.
// Só sai com teclado ou mouse: Reverter já vem selecionado, Esc reverte, ←/→/Tab trocam, Enter/Espaço confirmam.
Scope {
    id: root

    // 0 = Reverter, 1 = Manter
    property int choice: 0

    Connections {
        target: Telas

        function onPendingChanged(): void {
            if (Telas.pending)
                root.choice = 0;
        }
    }

    Variants {
        model: Telas.pending ? Quickshell.screens : []

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool focused: modelData.name === (Hypr.focusedMonitor?.name ?? "")

            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "eclipse-telas-confirm"
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.keyboardFocus: focused ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            color: "transparent"

            Rectangle {
                id: dim

                anchors.fill: parent
                color: Qt.alpha("black", 0.55)
                opacity: 0
                Component.onCompleted: opacity = 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200 * Sunrice.motion.spatialScale
                    }
                }

                // clique fora não faz nada: precisa escolher
                MouseArea {
                    anchors.fill: parent
                }
            }

            Item {
                id: keys

                anchors.fill: parent
                focus: true

                Keys.onPressed: event => {
                    switch (event.key) {
                    case Qt.Key_Escape:
                        Telas.revert();
                        break;
                    case Qt.Key_Left:
                    case Qt.Key_Right:
                    case Qt.Key_Tab:
                    case Qt.Key_Backtab:
                        root.choice = 1 - root.choice;
                        break;
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                    case Qt.Key_Space:
                        if (root.choice === 1)
                            Telas.keep();
                        else
                            Telas.revert();
                        break;
                    default:
                        return;
                    }
                    event.accepted = true;
                }
            }

            StyledRect {
                id: card

                anchors.centerIn: parent
                width: 500
                implicitHeight: col.implicitHeight + 56
                radius: 28
                color: Colours.palette.m3surfaceContainerHigh
                scale: 0.92
                opacity: 0
                Component.onCompleted: {
                    scale = 1;
                    opacity = 1;
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 260 * Sunrice.motion.spatialScale
                        easing.type: Easing.OutBack
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200 * Sunrice.motion.spatialScale
                    }
                }

                ColumnLayout {
                    id: col

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 28
                    spacing: 14

                    RowLayout {
                        spacing: 14

                        Rectangle {
                            implicitWidth: 48
                            implicitHeight: 48
                            radius: 24
                            color: Colours.palette.m3secondaryContainer

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "desktop_windows"
                                color: Colours.palette.m3onSecondaryContainer
                                fill: 1
                                fontStyle: Qt.font({ pointSize: 18 })
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Manter estas configurações de tela?")
                                font.pointSize: 15
                                wrapMode: Text.WordWrap
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Volta para a anterior em %1 s").arg(Telas.countdown)
                                color: Colours.palette.m3onSurfaceVariant
                                font.pointSize: 10
                            }
                        }
                    }

                    // tempo restante
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 6
                        radius: 3
                        color: Colours.palette.m3surfaceContainerHighest

                        Rectangle {
                            width: parent.width * Telas.countdown / Telas.confirmSeconds
                            height: parent.height
                            radius: 3
                            color: Colours.palette.m3primary

                            Behavior on width {
                                NumberAnimation {
                                    duration: 1000 * Sunrice.motion.spatialScale
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        spacing: 10

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr("Enter confirma · Esc reverte")
                            color: Colours.palette.m3outline
                            font.pointSize: 9
                            elide: Text.ElideRight
                        }

                        Repeater {
                            model: [Tr.tr("Reverter"), Tr.tr("Manter")]

                            delegate: StyledRect {
                                id: btn

                                required property string modelData
                                required property int index
                                readonly property bool sel: root.choice === index

                                implicitWidth: btnText.implicitWidth + 40
                                implicitHeight: 44
                                radius: sel ? 14 : 22
                                color: sel ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer
                                border.width: sel ? 2 : 0
                                border.color: Colours.palette.m3onSurface

                                Behavior on radius {
                                    NumberAnimation {
                                        duration: 150 * Sunrice.motion.spatialScale
                                    }
                                }

                                StateLayer {
                                    radius: btn.radius
                                    color: btn.sel ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    onClicked: {
                                        if (btn.index === 1)
                                            Telas.keep();
                                        else
                                            Telas.revert();
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.NoButton
                                    hoverEnabled: true
                                    onEntered: root.choice = btn.index
                                }

                                StyledText {
                                    id: btnText

                                    anchors.centerIn: parent
                                    text: btn.modelData
                                    color: btn.sel ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    font.pointSize: 11
                                    font.weight: Font.Medium
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
