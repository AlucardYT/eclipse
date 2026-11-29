pragma ComponentBehavior: Bound

import QtQuick

import qs.services

import "WeatherMood.js" as Mood
import qs.modules.widgets.ii

ExpressiveCardWidget {
    id: root

    configEntryName: "weather_collage"

    readonly property var current: Weather.data
    readonly property bool night: Mood.isNight(DateTime.clock.date, root.current?.sunrise, root.current?.sunset)
    readonly property string fam: Mood.family(root.current?.wCode ?? 113)
    readonly property var compass: ["N", "NNE", "NE", "ENE", "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW", "W", "WNW", "NW", "NNW"]
    readonly property real windTo: Math.max(0, root.compass.indexOf(String(root.current?.windDir ?? "N"))) * 22.5 + 180

    HoverHandler {
        id: hover
    }

    Item {
        id: sky
        x: 12
        y: 12
        width: 158
        height: 158

        MaterialShape {
            anchors.fill: parent
            shapeString: hover.hovered && root.actionsEnabled ? Mood.altShapeName(root.fam, root.night) : Mood.shapeName(root.fam, root.night)
            color: WidgetColorScheme.accentColor
        }

        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 4
            spacing: -8

            MaterialSymbol {
                anchors.horizontalCenter: parent.horizontalCenter
                text: WeatherIcons.getMaterialSymbol(root.current?.wCode ?? 113)
                iconSize: 26
                fill: 1
                color: WidgetColorScheme.onAccentColor
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Mood.number(root.current?.temp) + "°"
                color: WidgetColorScheme.onAccentColor
                font.family: Appearance.font.family.expressive
                font.pixelSize: 54
                font.weight: Font.Bold
            }
        }
    }

    Item {
        id: wind
        x: root.designWidth - width - 12
        y: 18
        width: 72
        height: 72

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: WidgetColorScheme.innerShapeColor
        }
        MaterialSymbol {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 8
            text: "arrow_upward"
            iconSize: 28
            fill: 1
            rotation: root.windTo
            color: WidgetColorScheme.textColorOnBg
            Behavior on rotation {
                animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
            }
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 11
            text: Mood.number(root.current?.wind)
            color: WidgetColorScheme.textColorOnBg
            font.family: Appearance.font.family.main
            font.pixelSize: 17
            font.variableAxes: ({ "wght": 700, "wdth": 60, "ROND": 100 })
        }
    }

    Item {
        id: humidity
        x: root.designWidth - width - 14
        y: root.designHeight - height - 14
        width: 104
        height: 104

        MaterialShape {
            anchors.fill: parent
            shapeString: "Clover4Leaf"
            color: WidgetColorScheme.pillFillColor
        }
        Column {
            anchors.centerIn: parent
            spacing: -2

            MaterialSymbol {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "humidity_percentage"
                iconSize: 18
                fill: 1
                color: WidgetColorScheme.textColorOnPillFill
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: String(root.current?.humidity ?? "--")
                color: WidgetColorScheme.textColorOnPillFill
                font.family: Appearance.font.family.main
                font.pixelSize: 22
                font.variableAxes: ({ "wght": 800, "wdth": 125, "ROND": 100 })
            }
        }
    }

    Item {
        id: uv
        x: 22
        y: root.designHeight - height - 10
        width: 60
        height: 60

        MaterialShape {
            anchors.fill: parent
            shapeString: "Sunny"
            color: WidgetColorScheme.highlightCircleColor
        }
        Column {
            anchors.centerIn: parent
            spacing: -4

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "UV"
                color: WidgetColorScheme.highlightTextColor
                font.family: Appearance.font.family.main
                font.pixelSize: 9
                font.letterSpacing: 1
                font.variableAxes: ({ "wght": 700, "wdth": 120, "ROND": 0 })
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: String(Math.round(Number(root.current?.uv ?? 0)))
                color: WidgetColorScheme.highlightTextColor
                font.family: Appearance.font.family.main
                font.pixelSize: 20
                font.variableAxes: ({ "wght": 600, "wdth": 100, "slnt": -10, "ROND": 100 })
            }
        }
    }
}
