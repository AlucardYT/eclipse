pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.services

CaelCard {
    id: root

    implicitWidth: 170
    implicitHeight: 170

    Ref {
        service: Time
    }

    Column {
        anchors.centerIn: parent
        spacing: -6

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("dddd")
            color: Colours.palette.m3primary
            font: Tokens.font.title.small
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("d")
            color: Colours.palette.m3onSurface
            font: Tokens.font.clock.size(72).weight(Font.Bold).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("MMMM")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.medium
        }
    }
}
