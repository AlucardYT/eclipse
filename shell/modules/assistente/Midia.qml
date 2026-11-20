pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.images
import qs.components.widgets
import qs.services
import qs.i18n
import qs.modules.dashboard.media as DashMedia

// Aba Mídia do painel do assistente: fundo com a capa desfocada, capa, controles,
// troca de player em chips e EasyEffects.
StyledClippingRect {
    id: root

    radius: Tokens.rounding.large

    // ---------- fundo: capa desfocada ----------
    FadeImage {
        id: bg

        anchors.centerIn: parent
        width: parent.width * 1.3
        height: parent.height * 1.3
        visible: !!Players.active
        source: Players.getArtUrl(Players.active)
        sourceSize: Qt.size(128, 128) // vai ser borrado mesmo: pequeno = leve

        layer.enabled: true
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 64
            saturation: 0.6
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: bg.visible
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha(Colours.palette.m3surface, 0.1)
            }
            GradientStop {
                position: 0.55
                color: Qt.alpha(Colours.palette.m3surface, 0.45)
            }
            GradientStop {
                position: 1
                color: Qt.alpha(Colours.palette.m3surface, 0.82)
            }
        }
    }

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
        anchors.margins: Tokens.padding.large
        contentHeight: layout.implicitHeight + Tokens.padding.large
        clip: true
        visible: !!Players.active

        ColumnLayout {
            id: layout

            width: parent.width
            spacing: Tokens.spacing.large

            CoverArt {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.padding.large
                implicitWidth: Math.min(layout.width * 0.78, 320)
                implicitHeight: implicitWidth
            }

            DashMedia.Details {
                Layout.fillWidth: true
                centered: true
            }

            // ---------- players (chips) ----------
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                spacing: Tokens.spacing.small
                visible: Players.list.length > 1

                Repeater {
                    model: Players.list.length > 1 ? Players.list : []

                    delegate: StyledRect {
                        id: playerItem

                        required property MprisPlayer modelData
                        readonly property bool current: Players.active === modelData

                        implicitWidth: playerRow.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: playerRow.implicitHeight + Tokens.padding.small * 2
                        radius: Tokens.rounding.full
                        color: current ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.6)

                        StateLayer {
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3onSurface
                            onClicked: Players.manualActive = playerItem.modelData
                        }

                        Row {
                            id: playerRow

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: playerItem.modelData.isPlaying ? "graphic_eq" : "music_note"
                                color: playerItem.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                fontStyle: Tokens.font.icon.small
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, layout.width * 0.6)
                                text: Players.getIdentity(playerItem.modelData)
                                font: Tokens.font.label.large
                                color: playerItem.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }

            DashMedia.EasyEffectsCard {
                Layout.fillWidth: true
            }
        }
    }
}
