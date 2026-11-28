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

// Relógio no biscoito: forma do Material 3 girando devagar, ponteiros e a data
// (ex-"Cookie Clock" do ii).
Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false
    readonly property real tam: 240

    implicitWidth: tam
    implicitHeight: tam

    Ref {
        service: Time
    }

    MaterialShape {
        anchors.centerIn: parent
        implicitSize: root.tam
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
        anchors.bottomMargin: root.tam * 0.18
        text: Time.format("ddd d").toUpperCase()
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.label.large
    }

    Ponteiro {
        comprimento: root.tam * 0.24
        espessura: 14
        color: Colours.palette.m3primary
        angulo: (Time.hours % 12) * 30 + Time.minutes * 0.5
    }

    Ponteiro {
        comprimento: root.tam * 0.34
        espessura: 10
        color: Colours.palette.m3secondary
        angulo: Time.minutes * 6
    }

    StyledRect {
        anchors.centerIn: parent
        width: 18
        height: 18
        radius: 9
        color: Colours.palette.m3tertiary
    }
}
