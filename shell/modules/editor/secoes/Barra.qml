pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Barra: em que lado da tela ela fica, como aparece e os atalhos para os itens.
StyledFlickable {
    id: root

    required property Item painel

    readonly property string posicao: GlobalConfig.bar.position

    contentHeight: coluna.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick

    RodaSuave {
        alvo: root
    }

    ColumnLayout {
        id: coluna

        width: root.width
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            text: Tr.tr("Position")
        }

        // quatro telinhas, cada uma com a barra num lado
        GridLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            columns: 4
            columnSpacing: Tokens.spacing.small

            Repeater {
                model: [
                    {
                        id: "left",
                        nome: Tr.tr("Left")
                    },
                    {
                        id: "top",
                        nome: Tr.tr("Top")
                    },
                    {
                        id: "right",
                        nome: Tr.tr("Right")
                    },
                    {
                        id: "bottom",
                        nome: Tr.tr("Bottom")
                    }
                ]

                StyledRect {
                    id: lado

                    required property var modelData
                    readonly property bool marcado: root.posicao === modelData.id
                    readonly property bool vertical: modelData.id === "left" || modelData.id === "right"

                    Layout.fillWidth: true
                    implicitHeight: 92
                    radius: Tokens.rounding.large
                    color: marcado ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        onClicked: {
                            GlobalConfig.bar.position = lado.modelData.id;
                            GlobalConfig.save();
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small
                        spacing: Tokens.spacing.extraSmall

                        // a telinha
                        StyledRect {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 64
                            implicitHeight: 42
                            radius: Tokens.rounding.small
                            color: Colours.palette.m3surfaceContainerLowest
                            border.width: 1
                            border.color: Colours.palette.m3outlineVariant

                            StyledRect {
                                x: lado.modelData.id === "right" ? parent.width - width - 3 : 3
                                y: lado.modelData.id === "bottom" ? parent.height - height - 3 : 3
                                width: lado.vertical ? 7 : parent.width - 6
                                height: lado.vertical ? parent.height - 6 : 7
                                radius: 3
                                color: lado.marcado ? Colours.palette.m3primary : Colours.palette.m3outline
                            }
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: lado.modelData.nome
                            horizontalAlignment: Text.AlignHCenter
                            color: lado.marcado ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.medium
                        }
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Always visible")
            subtext: Tr.tr("When off, the bar hides until you touch the edge")
            checked: GlobalConfig.bar.persistent
            onToggled: {
                GlobalConfig.bar.persistent = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Open on hover")
            subtext: Tr.tr("Bar panels open on hover")
            checked: GlobalConfig.bar.showOnHover
            onToggled: {
                GlobalConfig.bar.showOnHover = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Scroll to switch workspace")
            checked: GlobalConfig.bar.scrollActions.workspaces
            onToggled: {
                GlobalConfig.bar.scrollActions.workspaces = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Scroll to change volume")
            checked: GlobalConfig.bar.scrollActions.volume
            onToggled: {
                GlobalConfig.bar.scrollActions.volume = checked;
                GlobalConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Items")
        }

        NavRow {
            first: true
            icon: "drag_indicator"
            text: Tr.tr("Bar items")
            subtext: Tr.tr("Order and visibility")
            onClicked: root.painel.abrirNexus(6, 6)
        }

        NavRow {
            icon: "toggle_on"
            text: Tr.tr("Status icons")
            subtext: Tr.tr("Sound, mic, network, battery…")
            onClicked: root.painel.abrirNexus(6, 10)
        }

        NavRow {
            icon: "view_week"
            text: Tr.tr("Workspaces")
            onClicked: root.painel.abrirNexus(6, 7)
        }

        NavRow {
            icon: "schedule"
            text: Tr.tr("Clock")
            onClicked: root.painel.abrirNexus(6, 11)
        }

        NavRow {
            icon: "apps"
            text: Tr.tr("System tray")
            onClicked: root.painel.abrirNexus(6, 9)
        }

        NavRow {
            last: true
            icon: "tune"
            text: Tr.tr("More bar options")
            onClicked: root.painel.abrirNexus(6, 2)
        }
    }
}
