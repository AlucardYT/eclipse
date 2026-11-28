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

// Relógio empilhado: hora em cima, minuto embaixo, num quadrado (ex-"Flex/Stack Clock" do ii).
Cartao {
    id: root

    implicitWidth: 180
    implicitHeight: 180

    Ref {
        service: Time
    }

    Column {
        anchors.centerIn: parent
        spacing: -16

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.hourStr
            color: Colours.palette.m3primary
            font: Tokens.font.clock.size(54).weight(Font.Black).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.minuteStr
            color: Colours.palette.m3tertiary
            font: Tokens.font.clock.size(54).weight(Font.Black).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
        }
    }
}
