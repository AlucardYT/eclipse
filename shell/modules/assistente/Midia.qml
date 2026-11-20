pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.widgets
import qs.services
import qs.i18n
import qs.modules.dashboard.media as DashMedia

// Aba Mídia do painel do assistente: capa, detalhes/controles do dashboard e troca de player.
Item {
    id: root

    // sem mídia
    ColumnLayout {
        anchors.centerIn: parent
        spacing: Tokens.spacing.small
        visible: !Players.active

        MaterialIcon {
            Layout.alignment: Qt.AlignHCenter
            text: "music_off"
            color: Colours.palette.m3outline
            fontStyle: Tokens.font.icon.large
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Tr.tr("Nada tocando")
            color: Colours.palette.m3outline
            font: Tokens.font.title.small
        }
    }

    StyledFlickable {
        anchors.fill: parent
        contentHeight: layout.implicitHeight
        clip: true
        visible: !!Players.active

        ColumnLayout {
            id: layout

            width: parent.width
            spacing: Tokens.spacing.large

            CoverArt {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.padding.medium
                implicitWidth: Math.min(layout.width * 0.7, 280)
                implicitHeight: implicitWidth
            }

            DashMedia.Details {
                Layout.fillWidth: true
            }

            // ---------- players ----------
            StyledText {
                Layout.topMargin: Tokens.spacing.small
                visible: Players.list.length > 1
                text: Tr.tr("Players")
                font: Tokens.font.label.large
                color: Colours.palette.m3onSurfaceVariant
            }

            Repeater {
                model: Players.list.length > 1 ? Players.list : []

                delegate: StyledRect {
                    id: playerItem

                    required property MprisPlayer modelData
                    readonly property bool current: Players.active === modelData

                    Layout.fillWidth: true
                    implicitHeight: playerRow.implicitHeight + Tokens.padding.medium * 2
                    radius: Tokens.rounding.large
                    color: current ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer

                    StateLayer {
                        radius: Tokens.rounding.large
                        color: Colours.palette.m3onSurface
                        onClicked: Players.manualActive = playerItem.modelData
                    }

                    RowLayout {
                        id: playerRow

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: playerItem.modelData.isPlaying ? "graphic_eq" : "music_note"
                            color: playerItem.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.small
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: Players.getIdentity(playerItem.modelData)
                                font: Tokens.font.label.large
                                color: playerItem.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: playerItem.modelData.trackTitle || Tr.tr("Sem título")
                                font: Tokens.font.body.small
                                color: Colours.palette.m3outline
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }
}
