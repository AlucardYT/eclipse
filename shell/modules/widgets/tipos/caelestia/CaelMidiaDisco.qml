pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

// Mídia de disco: a capa num CD que gira enquanto toca (ex-"CD Media" do ii).
Cartao {
    id: root

    implicitWidth: 200
    implicitHeight: col.implicitHeight + Tokens.padding.large * 2

    ColumnLayout {
        id: col

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        Item {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 130
            implicitHeight: 130

            CapaRedonda {
                id: disco

                anchors.fill: parent
                raio: width / 2

                RotationAnimation on rotation {
                    running: !root.paused && (Players.active?.isPlaying ?? false)
                    from: disco.rotation
                    to: disco.rotation + 360
                    duration: 8000
                    loops: Animation.Infinite
                }
            }

            // furo do CD
            StyledRect {
                anchors.centerIn: parent
                width: 26
                height: 26
                radius: 13
                color: Colours.tPalette.m3surface
                border.width: 3
                border.color: Qt.alpha(Colours.palette.m3onSurface, 0.2)
            }
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: (Players.active?.trackTitle ?? Tr.tr("Sem mídia")) || Tr.tr("Título desconhecido")
            color: Colours.palette.m3primary
            font: Tokens.font.label.large
            elide: Text.ElideRight
        }

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.extraSmall

            IconButton {
                type: IconButton.Text
                icon: "skip_previous"
                onClicked: Players.active?.previous()
            }

            IconButton {
                icon: Players.active?.isPlaying ? "pause" : "play_arrow"
                isRound: true
                shapeMorph: true
                onClicked: Players.active?.togglePlaying()
            }

            IconButton {
                type: IconButton.Text
                icon: "skip_next"
                onClicked: Players.active?.next()
            }
        }
    }
}
