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

// Mídia compacta numa pílula: capa, música e controles (ex-"Compact Media" do ii).
Cartao {
    id: root

    implicitWidth: 400
    implicitHeight: linha.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.full

    RowLayout {
        id: linha

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        spacing: Tokens.spacing.medium

        CapaRedonda {
            implicitWidth: 52
            implicitHeight: 52
            raio: 26
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: (Players.active?.trackTitle ?? Tr.tr("Sem mídia")) || Tr.tr("Título desconhecido")
                color: Colours.palette.m3primary
                font: Tokens.font.label.large
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: Players.active?.trackArtist ?? ""
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }

        IconButton {
            type: IconButton.Text
            icon: "skip_previous"
            disabled: !Players.active?.canGoPrevious
            onClicked: Players.active?.previous()
        }

        IconButton {
            icon: Players.active?.isPlaying ? "pause" : "play_arrow"
            isRound: true
            shapeMorph: true
            disabled: !Players.active?.canTogglePlaying
            onClicked: Players.active?.togglePlaying()
        }

        IconButton {
            type: IconButton.Text
            icon: "skip_next"
            disabled: !Players.active?.canGoNext
            onClicked: Players.active?.next()
        }
    }
}
