pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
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
                color: Qt.alpha(Colours.palette.m3scrim, 0.55)
                opacity: 0
                Component.onCompleted: opacity = 1

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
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

            Surface {
                id: card

                anchors.centerIn: parent
                width: Math.min(parent.width - Tokens.padding.large * 2, Tokens.sizes.nexus.maxDialogWidth + Tokens.padding.extraExtraLarge * 2)
                implicitHeight: col.implicitHeight + Tokens.padding.extraLarge * 2
                radius: Tokens.rounding.extraLarge
                level: Surface.High
                layered: false
                scale: 0.92
                opacity: 0
                Component.onCompleted: {
                    scale = 1;
                    opacity = 1;
                }

                Behavior on scale {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }
                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }

                ColumnLayout {
                    id: col

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.extraLarge
                    spacing: Tokens.spacing.medium

                    RowLayout {
                        spacing: Tokens.spacing.medium

                        StyledRect {
                            implicitWidth: icon.implicitWidth + Tokens.padding.medium * 2
                            implicitHeight: implicitWidth
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3secondaryContainer

                            MaterialIcon {
                                id: icon

                                anchors.centerIn: parent
                                text: "desktop_windows"
                                color: Colours.palette.m3onSecondaryContainer
                                fill: 1
                                fontStyle: Tokens.font.icon.large
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Manter estas configurações de tela?")
                                font: Tokens.font.title.medium
                                wrapMode: Text.WordWrap
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Volta para a anterior em %1 s").arg(Telas.countdown)
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }
                        }
                    }

                    StyledRect {
                        Layout.fillWidth: true
                        implicitHeight: Tokens.spacing.extraSmall + Tokens.spacing.extraSmall / 2
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3surfaceContainerHighest

                        StyledRect {
                            width: parent.width * Telas.countdown / Telas.confirmSeconds
                            height: parent.height
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3primary

                            Behavior on width {
                                Anim {
                                    type: Anim.StandardLarge
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: Tokens.spacing.small
                        spacing: Tokens.spacing.small

                        StyledText {
                            Layout.fillWidth: true
                            text: Tr.tr("Enter confirma · Esc reverte")
                            color: Colours.palette.m3outline
                            font: Tokens.font.label.small
                            elide: Text.ElideRight
                        }

                        Repeater {
                            model: [Tr.tr("Reverter"), Tr.tr("Manter")]

                            delegate: StyledRect {
                                id: btn

                                required property string modelData
                                required property int index
                                readonly property bool sel: root.choice === index

                                implicitWidth: btnText.implicitWidth + Tokens.padding.large * 2
                                implicitHeight: btnText.implicitHeight + Tokens.padding.medium * 2
                                radius: sel ? Tokens.rounding.medium : implicitHeight / 2
                                color: sel ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer

                                Behavior on radius {
                                    Anim {
                                        type: Anim.FastSpatial
                                    }
                                }

                                StateLayer {
                                    color: btn.sel ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    onContainsMouseChanged: {
                                        if (containsMouse)
                                            root.choice = btn.index;
                                    }
                                    onClicked: {
                                        if (btn.index === 1)
                                            Telas.keep();
                                        else
                                            Telas.revert();
                                    }
                                }

                                StyledText {
                                    id: btnText

                                    anchors.centerIn: parent
                                    text: btn.modelData
                                    color: btn.sel ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    font: Tokens.font.label.large
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
