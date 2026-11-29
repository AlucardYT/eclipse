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

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.full

    Ref {
        service: Time
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        StyledRect {
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: 44
            radius: 22
            color: Colours.palette.m3primary

            StyledText {
                anchors.centerIn: parent
                text: Time.format("d")
                color: Colours.palette.m3onPrimary
                font: Tokens.font.title.medium
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                text: Time.format("dddd")
                font: Tokens.font.title.small
            }

            StyledText {
                text: Time.format("MMMM yyyy")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
            }
        }
    }
}
