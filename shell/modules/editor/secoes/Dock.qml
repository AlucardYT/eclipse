pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Dock: ligar, como aparece e os apps fixados (uma prévia da dock; o x tira o app).
StyledFlickable {
    id: root

    required property Item painel

    function mover(i: int, d: int): void {
        const l = [...DockSettings.pinnedApps];
        const j = i + d;
        if (j < 0 || j >= l.length)
            return;
        [l[i], l[j]] = [l[j], l[i]];
        DockSettings.pinnedApps = l;
    }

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

        ToggleRow {
            Layout.topMargin: Tokens.spacing.small
            first: true
            text: Tr.tr("Dock ligada")
            subtext: Tr.tr("A barra de apps na parte de baixo da tela")
            checked: DockSettings.enabled
            onToggled: DockSettings.enabled = checked
        }

        ToggleRow {
            enabled: DockSettings.enabled
            text: Tr.tr("Aparecer ao passar o mouse")
            subtext: Tr.tr("Desligado, ela aparece arrastando da borda de baixo")
            checked: DockSettings.showOnHover
            onToggled: DockSettings.showOnHover = checked
        }

        StepperRow {
            last: true
            enabled: DockSettings.enabled
            label: Tr.tr("Apps em tamanho cheio")
            subtext: Tr.tr("Com mais apps que isso os ícones vão encolhendo")
            value: DockSettings.maxSlots
            from: 3
            to: 16
            onMoved: v => DockSettings.maxSlots = Math.round(v)
        }

        SectionHeader {
            text: Tr.tr("Apps fixados")
        }

        // prévia da dock
        StyledRect {
            Layout.fillWidth: true
            implicitHeight: fixados.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surfaceContainerHigh
            opacity: DockSettings.enabled ? 1 : 0.5

            Flow {
                id: fixados

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.small

                Repeater {
                    model: DockSettings.pinnedApps

                    Item {
                        id: app

                        required property string modelData
                        required property int index
                        readonly property var entrada: DesktopEntries.heuristicLookup(modelData)

                        width: 64
                        height: 78

                        HoverHandler {
                            id: pairarApp
                        }

                        StyledRect {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 52
                            height: 52
                            radius: Tokens.rounding.large
                            color: pairarApp.hovered ? Colours.palette.m3surfaceContainerHighest : "transparent"

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 40
                                source: Quickshell.iconPath(app.entrada?.icon ?? app.modelData, "application-x-executable")
                            }
                        }

                        StyledText {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            text: app.entrada?.name ?? app.modelData
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                        }

                        // tirar e mover
                        Row {
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.topMargin: -6
                            visible: pairarApp.hovered
                            spacing: 0

                            Botaozinho {
                                icone: "chevron_left"
                                visible: app.index > 0
                                onClicado: root.mover(app.index, -1)
                            }

                            Botaozinho {
                                icone: "close"
                                erro: true
                                onClicado: DockSettings.pinnedApps = DockSettings.pinnedApps.filter(a => a !== app.modelData)
                            }

                            Botaozinho {
                                icone: "chevron_right"
                                visible: app.index < DockSettings.pinnedApps.length - 1
                                onClicado: root.mover(app.index, 1)
                            }
                        }
                    }
                }
            }
        }

        NavRow {
            Layout.topMargin: Tokens.spacing.small
            first: true
            last: true
            icon: "add"
            text: Tr.tr("Fixar apps e mais opções")
            onClicked: root.painel.abrirNexus(6, 15)
        }
    }

    component Botaozinho: StyledRect {
        id: b

        property string icone
        property bool erro

        signal clicado

        implicitWidth: 22
        implicitHeight: 22
        radius: 11
        color: erro ? Colours.palette.m3errorContainer : Colours.palette.m3secondaryContainer

        StateLayer {
            onClicked: b.clicado()
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: b.icone
            color: b.erro ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSecondaryContainer
            font.pointSize: 10
        }
    }
}
