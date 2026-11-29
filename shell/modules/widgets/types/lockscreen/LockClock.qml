import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
import "../caelestia"

import "../../../lock/center" as LC

CaelCard {
    id: root

    color: "transparent"
    rim: false

    Ref {
        service: Time
    }
    implicitWidth: column.implicitWidth + 32
    implicitHeight: column.implicitHeight + 16

    Column {
        id: column

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        LC.Clock {
            anchors.horizontalCenter: parent.horizontalCenter
            centerScale: 1.4
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format(Tr.trCtx("dddd • MMM d", "date format")).toUpperCase()
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.builders.large.weight(Font.DemiBold).build()
        }
    }
}
