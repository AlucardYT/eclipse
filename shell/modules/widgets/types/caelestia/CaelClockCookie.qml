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

Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false
    readonly property real dialSize: 240

    implicitWidth: dialSize
    implicitHeight: dialSize

    Ref {
        service: Time
    }

    MaterialShape {
        anchors.centerIn: parent
        implicitSize: root.dialSize
        shape: MaterialShape.Cookie12Sided
        color: Colours.tPalette.m3surface

        RotationAnimation on rotation {
            running: !root.paused
            from: 0
            to: 360
            duration: 60000
            loops: Animation.Infinite
        }
    }

    StyledText {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.verticalCenter
        anchors.bottomMargin: root.dialSize * 0.18
        text: Time.format("ddd d").toUpperCase()
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.label.large
    }

    CaelHand {
        span: root.dialSize * 0.24
        thickness: 14
        color: Colours.palette.m3primary
        angleDeg: (Time.hours % 12) * 30 + Time.minutes * 0.5
    }

    CaelHand {
        span: root.dialSize * 0.34
        thickness: 10
        color: Colours.palette.m3secondary
        angleDeg: Time.minutes * 6
    }

    StyledRect {
        anchors.centerIn: parent
        width: 18
        height: 18
        radius: 9
        color: Colours.palette.m3tertiary
    }
}
