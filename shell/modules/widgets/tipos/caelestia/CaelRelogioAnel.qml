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

// Relógio de anel: a hora no meio e o anel enchendo com os minutos da hora
// (ex-"WearOS Arc Clock" do ii, com o anel do dashboard).
Cartao {
    id: root

    implicitWidth: 200
    implicitHeight: 200
    radius: width / 2

    Ref {
        service: Time
    }

    CircularProgress {
        anchors.centerIn: parent
        implicitSize: root.width - Tokens.padding.large * 2
        strokeWidth: 10
        value: (Time.minutes * 60 + Time.seconds) / 3600
        fgColour: Colours.palette.m3primary
    }

    Column {
        anchors.centerIn: parent
        spacing: -4

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${Time.hourStr}:${Time.minuteStr}`
            color: Colours.palette.m3onSurface
            font: Tokens.font.clock.size(30).weight(Font.Bold).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("ddd, d MMM")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.large
        }
    }
}
