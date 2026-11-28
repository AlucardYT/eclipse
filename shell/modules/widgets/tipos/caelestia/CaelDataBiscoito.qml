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

// Data no biscoito: o dia do mês numa forma do Material 3 (ex-"Date Stack" do ii).
Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false

    implicitWidth: 170
    implicitHeight: 170

    Ref {
        service: Time
    }

    MaterialShape {
        anchors.centerIn: parent
        implicitSize: root.width
        shape: MaterialShape.Cookie9Sided
        color: Colours.palette.m3primaryContainer
    }

    Column {
        anchors.centerIn: parent
        spacing: -8

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("MMM").toUpperCase()
            color: Colours.palette.m3onPrimaryContainer
            font: Tokens.font.label.large
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("d")
            color: Colours.palette.m3onPrimaryContainer
            font: Tokens.font.clock.size(64).weight(Font.Black).family(GlobalConfig.appearance.font.clock || GlobalConfig.appearance.font.body.family).build()
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format("ddd")
            color: Colours.palette.m3onPrimaryContainer
            font: Tokens.font.label.large
        }
    }
}
