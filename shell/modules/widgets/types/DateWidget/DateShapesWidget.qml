pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "calendar_date_shapes"

    visibleWhenLocked: root.lockBehavior === "keep" || root.lockBehavior === "custom"
                    || root.lockBehavior === "center"
                    || root.lockBehavior === "lockOnly"
                    || (Config.options.lock.centerWidget === "calendar_date_shapes")

    opacity: {
        if (root.lockBehavior === "lockOnly")
            return GlobalStates.screenLocked ? 1 : 0;
        if (GlobalStates.screenLocked && !visibleWhenLocked)
            return 0;
        return 1;
    }

    readonly property var options: Config.options?.background?.widgets?.calendar_date_shapes ?? ({})
    readonly property real contentScale: (root.options?.widgetSize ?? 100) / 100.0
    readonly property var dayShape: MaterialShape.Shape[root.options?.dayShape ?? "Clover4Leaf"] ?? MaterialShape.Shape.Clover4Leaf
    readonly property var hoverShape: root.dayShape === MaterialShape.Shape.Cookie12Sided
        ? MaterialShape.Shape.Cookie9Sided : MaterialShape.Shape.Cookie12Sided
    readonly property bool showWeekShapes: root.options?.showWeekShapes ?? true

    readonly property real designWidth: 492
    readonly property real designHeight: 240
    readonly property real padding: 22
    readonly property real shapeSize: 270
    readonly property real shapeOnCard: 0.74
    readonly property real dayFigureSize: 124
    readonly property real textColumnWidth: 250
    readonly property real weekDot: 14
    readonly property real todayDot: 26
    readonly property real weekGap: 9

    implicitWidth: root.designWidth * root.contentScale
    implicitHeight: root.designHeight * root.contentScale

    CalendarWidgetData {
        id: cal
    }

    Item {
        anchors.centerIn: parent
        width: root.designWidth
        height: root.designHeight
        scale: root.contentScale

        HoverHandler {
            id: hover
        }

        StyledRectangularShadow {
            target: card
            visible: Config.options.background.widgets.enableShadows ?? true
        }

        ClippingRectangle {
            id: card
            anchors.fill: parent
            radius: Appearance.rounding.large
            color: WidgetColorScheme.tintBackground(WidgetColorScheme.cardBgColor)

            MaterialShape {
                id: bigShape
                x: card.width - root.shapeSize * root.shapeOnCard
                y: card.height - root.shapeSize * root.shapeOnCard
                implicitSize: root.shapeSize
                shape: hover.hovered ? root.hoverShape : root.dayShape
                color: WidgetColorScheme.accentColor
            }

            Text {
                x: bigShape.x + (card.width - bigShape.x - width) / 2
                y: bigShape.y + (card.height - bigShape.y - height) / 2
                text: cal.today.getDate()
                color: WidgetColorScheme.onAccentColor
                font.family: Appearance.font.family.main
                font.pixelSize: root.dayFigureSize
                font.variableAxes: ({ "wght": 860, "wdth": 30, "ROND": 100, "opsz": 144 })
                renderType: Text.QtRendering
            }

            Text {
                id: weekday
                x: root.padding
                y: root.padding - 6
                width: root.textColumnWidth
                height: 84
                text: cal.locale.toString(cal.today, "dddd").toUpperCase()
                color: WidgetColorScheme.textColorOnBg
                font.family: Appearance.font.family.main
                font.pixelSize: 72
                font.variableAxes: ({ "wght": 900, "wdth": 112, "ROND": 100, "opsz": 144 })
                fontSizeMode: Text.Fit
                minimumPixelSize: 28
                verticalAlignment: Text.AlignBottom
                renderType: Text.QtRendering
            }

            Rectangle {
                id: monthChip
                x: root.padding
                anchors.top: weekday.bottom
                anchors.topMargin: 8
                width: monthRow.implicitWidth + 30
                height: 38
                radius: Appearance.rounding.full
                color: WidgetColorScheme.pillFillColor

                Row {
                    id: monthRow
                    anchors.centerIn: parent
                    spacing: 8

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: cal.locale.toString(cal.today, "MMMM")
                        color: WidgetColorScheme.textColorOnPillFill
                        font.pixelSize: Appearance.font.pixelSize.larger
                        font.variableAxes: ({ "wght": 650, "wdth": 100, "ROND": 100 })
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: cal.today.getFullYear()
                        color: WidgetColorScheme.textColorOnPillFill
                        opacity: 0.7
                        font.family: Appearance.font.family.main
                        font.pixelSize: Appearance.font.pixelSize.smaller
                    }
                }
            }

            Row {
                visible: root.showWeekShapes
                x: root.padding + 2
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.padding
                height: root.todayDot
                spacing: root.weekGap

                Repeater {
                    model: cal.currentWeek

                    delegate: Item {
                        id: dot
                        required property var modelData
                        readonly property bool today: cal.isToday(dot.modelData)
                        readonly property bool past: dot.modelData < cal.today && !dot.today
                        width: dot.today ? root.todayDot : root.weekDot
                        height: root.todayDot

                        MaterialShape {
                            anchors.centerIn: parent
                            implicitSize: dot.today ? root.todayDot : root.weekDot
                            shape: dot.today ? MaterialShape.Shape.Sunny : MaterialShape.Shape.Circle
                            color: dot.today || dot.past ? WidgetColorScheme.accentColor : WidgetColorScheme.pillBgColor
                        }
                    }
                }
            }
        }
    }
}
