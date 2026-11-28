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

// Relógio digital: horas grandes e a data embaixo (ex-"Digital Clock" do ii).
Cartao {
    id: root

    implicitWidth: col.implicitWidth + Tokens.padding.extraLarge * 2
    implicitHeight: col.implicitHeight + Tokens.padding.large * 2

    Ref {
        service: Time
    }

    ColumnLayout {
        id: col

        anchors.centerIn: parent
        spacing: 0

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 6

            StyledText {
                text: Time.hourStr
                color: Colours.palette.m3primary
                font: Tokens.font.clock.size(64).weight(Font.Bold).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
            }

            StyledText {
                text: ":"
                color: Colours.palette.m3tertiary
                font: Tokens.font.clock.size(64).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
            }

            StyledText {
                text: Time.minuteStr
                color: Colours.palette.m3secondary
                font: Tokens.font.clock.size(64).weight(Font.Bold).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Time.format("dddd, d MMMM")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.title.small
        }
    }
}
