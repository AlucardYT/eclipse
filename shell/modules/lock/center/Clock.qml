pragma ComponentBehavior: Bound

import QtQuick
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    required property real centerScale
    readonly property string style: ShellExtras.lockClockStyle || "split"

    implicitWidth: loader.item?.implicitWidth ?? 0
    implicitHeight: loader.item?.implicitHeight ?? 0

    Loader {
        id: loader

        anchors.centerIn: parent
        sourceComponent: root.style === "stacked" ? stackedComp : root.style === "inline" ? inlineComp : root.style === "analog" ? analogComp : splitComp
    }

    Component {
        id: splitComp

        Item {
            id: split

            implicitWidth: hours.implicitWidth + minutes.implicitWidth + Tokens.spacing.small
            implicitHeight: hourMetrics.tightBoundingRect.height

            function calcTopOff(metrics: TextMetrics): real {
                return metrics.tightBoundingRect.y - metrics.boundingRect.y;
            }

            StyledText {
                id: hours

                y: -split.calcTopOff(hourMetrics)
                text: Time.hourStr
                color: Colours.palette.m3primary
                font: Tokens.font.headline.builders.large.scale(7 * root.centerScale).width(30).build()

                TextMetrics {
                    id: hourMetrics

                    text: hours.text
                    font: hours.font
                }
            }

            StyledText {
                id: minutes

                anchors.right: parent.right
                y: -split.calcTopOff(minuteMetrics)

                text: Time.minuteStr
                color: Colours.palette.m3secondary
                font: Tokens.font.headline.builders.large.scale((Units.twelveHourClock ? 3.8 : 7) * root.centerScale).width(30).build()

                TextMetrics {
                    id: minuteMetrics

                    text: minutes.text
                    font: minutes.font
                }
            }

            Loader {
                anchors.left: minutes.left
                anchors.leftMargin: minuteMetrics.tightBoundingRect.x
                y: hourMetrics.tightBoundingRect.height - implicitHeight

                active: Units.twelveHourClock
                asynchronous: true

                sourceComponent: StyledRect {
                    color: Colours.tPalette.m3surfaceContainerHigh
                    radius: Tokens.rounding.large

                    implicitWidth: minuteMetrics.tightBoundingRect.width
                    implicitHeight: amPmMetrics.tightBoundingRect.height + Tokens.padding.large * 2

                    StyledText {
                        id: amPm

                        anchors.centerIn: parent
                        width: amPmMetrics.tightBoundingRect.width
                        height: amPmMetrics.tightBoundingRect.height
                        transform: Translate {
                            x: -amPmMetrics.tightBoundingRect.x
                            y: -split.calcTopOff(amPmMetrics)
                        }

                        text: Time.amPmStr
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.headline.builders.small.scale(2 * root.centerScale).width(30).build()

                        TextMetrics {
                            id: amPmMetrics

                            text: amPm.text
                            font: amPm.font
                        }
                    }
                }
            }
        }
    }

    Component {
        id: stackedComp

        Item {
            id: stacked

            readonly property real gap: Tokens.spacing.large * root.centerScale

            implicitWidth: Math.max(topMetrics.tightBoundingRect.width, bottomMetrics.tightBoundingRect.width)
            implicitHeight: topMetrics.tightBoundingRect.height + bottomMetrics.tightBoundingRect.height + gap

            StyledText {
                id: topText

                x: (stacked.width - topMetrics.tightBoundingRect.width) / 2 - topMetrics.tightBoundingRect.x
                y: -(topMetrics.tightBoundingRect.y - topMetrics.boundingRect.y)
                text: Time.hourStr
                color: Colours.palette.m3primary
                font: Tokens.font.headline.builders.large.scale(3.3 * root.centerScale).weight(Font.Black).build()

                TextMetrics {
                    id: topMetrics

                    text: topText.text
                    font: topText.font
                }
            }

            StyledText {
                id: bottomText

                x: (stacked.width - bottomMetrics.tightBoundingRect.width) / 2 - bottomMetrics.tightBoundingRect.x
                y: topMetrics.tightBoundingRect.height + stacked.gap - (bottomMetrics.tightBoundingRect.y - bottomMetrics.boundingRect.y)
                text: Time.minuteStr
                color: Colours.palette.m3tertiary
                font: Tokens.font.headline.builders.large.scale(3.3 * root.centerScale).weight(Font.Black).build()

                TextMetrics {
                    id: bottomMetrics

                    text: bottomText.text
                    font: bottomText.font
                }
            }
        }
    }

    Component {
        id: inlineComp

        Row {
            spacing: Tokens.spacing.medium * root.centerScale

            StyledText {
                id: inlineTime

                text: Time.hourStr + ":" + Time.minuteStr
                color: Colours.palette.m3primary
                font: Tokens.font.headline.builders.large.scale(4.2 * root.centerScale).weight(Font.Medium).build()
            }

            StyledText {
                anchors.baseline: inlineTime.baseline
                visible: Units.twelveHourClock
                text: Time.amPmStr
                color: Colours.palette.m3secondary
                font: Tokens.font.headline.builders.large.scale(1.6 * root.centerScale).build()
            }
        }
    }

    Component {
        id: analogComp

        Item {
            id: dial

            readonly property real size: 260 * root.centerScale

            implicitWidth: size
            implicitHeight: size

            Repeater {
                model: 60

                StyledRect {
                    required property int index
                    readonly property bool major: index % 5 === 0

                    x: dial.size / 2 - width / 2
                    y: 2
                    width: major ? 5 * root.centerScale : 2
                    height: (major ? 16 : 7) * root.centerScale
                    radius: width / 2
                    color: major ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant
                    transform: Rotation {
                        origin.x: width / 2
                        origin.y: dial.size / 2 - 2
                        angle: index * 6
                    }
                }
            }

            Hand {
                span: dial.size * 0.27
                thickness: 11 * root.centerScale
                color: Colours.palette.m3primary
                rotation: (Time.hours % 12) * 30 + Time.minutes * 0.5
            }

            Hand {
                span: dial.size * 0.38
                thickness: 8 * root.centerScale
                color: Colours.palette.m3secondary
                rotation: Time.minutes * 6
            }

            StyledRect {
                anchors.centerIn: parent
                width: 16 * root.centerScale
                height: width
                radius: width / 2
                color: Colours.palette.m3tertiary
            }
        }
    }

    component Hand: StyledRect {
        property real span
        property real thickness

        x: parent.width / 2 - width / 2
        y: parent.height / 2 - span
        width: thickness
        height: span + thickness / 2
        radius: thickness / 2
        transformOrigin: Item.Bottom
    }
}
