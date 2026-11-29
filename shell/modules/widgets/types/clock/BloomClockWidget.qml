pragma ComponentBehavior: Bound

import QtQuick

import qs.services
import qs.modules.widgets.ii

ExpressiveCardWidget {
    id: root

    configEntryName: "clock_bloom"
    showCard: false

    readonly property real bodySize: 236
    readonly property real hourSize: 112
    readonly property real minuteSize: 76
    readonly property real lineOverlap: 30

    readonly property bool filled: root.options?.filled ?? false
    readonly property color colBody: root.filled ? WidgetColorScheme.accentColor : WidgetColorScheme.tintBackground(WidgetColorScheme.cardBgColor)
    readonly property color colHours: root.filled ? WidgetColorScheme.onAccentColor : WidgetColorScheme.accentColor
    readonly property color colMinutes: root.filled ? WidgetColorScheme.onAccentColor : WidgetColorScheme.textColorOnBg

    HoverHandler {
        id: hover
        enabled: root.actionsEnabled
    }

    ShapeClockSurfaces {
        anchors.fill: parent

        MaterialShape {
            anchors.centerIn: parent
            implicitSize: root.bodySize
            shapeString: hover.hovered ? "Cookie12Sided" : "Sunny"
            color: root.colBody
            Behavior on color {
                animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
            }
        }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 2
        spacing: -root.lineOverlap

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: DateTime.hours
            color: root.colHours
            font.family: Appearance.font.family.main
            font.pixelSize: root.hourSize
            font.variableAxes: ({ "wght": 760, "wdth": 40, "ROND": 100, "opsz": 144 })
            renderType: Text.QtRendering
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: DateTime.minutes
            color: root.colMinutes
            font.family: Appearance.font.family.main
            font.pixelSize: root.minuteSize
            font.variableAxes: ({ "wght": 300, "wdth": 120, "slnt": -10, "ROND": 0, "opsz": 144 })
            renderType: Text.QtRendering
        }
    }

    StyledText {
        visible: DateTime.use12HourClock
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: DateTime.meridiem.toUpperCase()
        color: root.colMinutes
        font.family: Appearance.font.family.main
        font.pixelSize: Appearance.font.pixelSize.smallest
        font.letterSpacing: 1.5
        font.variableAxes: ({ "wght": 700, "wdth": 125 })
    }
}
