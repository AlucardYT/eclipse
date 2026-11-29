pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "clock_flex"

    readonly property real contentScale: (Config.options.background.widgets.clock_flex.widgetSize ?? 100) / 100.0
    implicitWidth: 240 * contentScale
    implicitHeight: 240 * contentScale

    readonly property string hour: DateTime.time.split(":")[0].padStart(2, "0")
    readonly property string minute: DateTime.time.split(":")[1].split(" ")[0].padStart(2, "0")

    readonly property string d0: hour.charAt(0)
    readonly property string d1: hour.charAt(1)
    readonly property string d2: minute.charAt(0)
    readonly property string d3: minute.charAt(1)

    readonly property bool useAltColors: Config.options.background.widgets.clock_flex.useAltColors ?? false
    readonly property color colorDiagonalA: WidgetColorScheme.textColorOnBg
    readonly property color colorDiagonalB: WidgetColorScheme.accentColor

    readonly property real strokeWidth: root.width * 0.020

    readonly property real cellW: root.width * 0.66
    readonly property real cellH: root.height * 0.66

    readonly property real col0X: root.width * 0.00
    readonly property real col1X: root.width * 0.30
    readonly property real row0Y: root.height * -0.04
    readonly property real row1Y: root.height * 0.42

    readonly property real glyphPixelSize: root.height * 0.66

    readonly property var strokeOffsets: [
        { dx: 0, dy: 0 },
        { dx: -strokeWidth, dy: 0 },
        { dx: strokeWidth, dy: 0 },
        { dx: 0, dy: -strokeWidth },
        { dx: 0, dy: strokeWidth },
        { dx: -strokeWidth * 0.92, dy: -strokeWidth * 0.38 },
        { dx: strokeWidth * 0.92, dy: -strokeWidth * 0.38 },
        { dx: -strokeWidth * 0.92, dy: strokeWidth * 0.38 },
        { dx: strokeWidth * 0.92, dy: strokeWidth * 0.38 },
        { dx: -strokeWidth * 0.38, dy: -strokeWidth * 0.92 },
        { dx: strokeWidth * 0.38, dy: -strokeWidth * 0.92 },
        { dx: -strokeWidth * 0.38, dy: strokeWidth * 0.92 },
        { dx: strokeWidth * 0.38, dy: strokeWidth * 0.92 },
        { dx: -strokeWidth * 0.707, dy: -strokeWidth * 0.707 },
        { dx: strokeWidth * 0.707, dy: -strokeWidth * 0.707 },
        { dx: -strokeWidth * 0.707, dy: strokeWidth * 0.707 },
        { dx: strokeWidth * 0.707, dy: strokeWidth * 0.707 }
    ]

    StyledDropShadow {
        id: bgShadow
        target: container
        visible: Config.options.background.widgets.enableShadows ?? false
    }

    Item {
        id: container
        anchors.fill: parent

        component Digit: Text {
            width: root.cellW
            height: root.cellH
            font {
                family: "Google Sans Flex"
                weight: 1000
                bold: true
                pixelSize: root.glyphPixelSize
                variableAxes: ({ "wght": 1000 })
            }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        Item {
            id: layer0Source
            anchors.fill: parent
            visible: false

            Digit {
                x: root.col0X
                y: root.row0Y
                text: root.d0
                color: root.colorDiagonalA
            }
        }

        Item {
            id: layer0Mask
            anchors.fill: parent
            visible: false

            Repeater {
                model: root.strokeOffsets
                Item {
                    id: strokeDel0
                    required property var modelData
                    anchors.fill: parent

                    Digit {
                        x: root.col1X + strokeDel0.modelData.dx
                        y: root.row0Y + strokeDel0.modelData.dy
                        text: root.d1
                        color: "black"
                    }
                    Digit {
                        x: root.col0X + strokeDel0.modelData.dx
                        y: root.row1Y + strokeDel0.modelData.dy
                        text: root.d2
                        color: "black"
                    }
                    Digit {
                        x: root.col1X + strokeDel0.modelData.dx
                        y: root.row1Y + strokeDel0.modelData.dy
                        text: root.d3
                        color: "black"
                    }
                }
            }
        }

        OpacityMask {
            anchors.fill: parent
            source: layer0Source
            maskSource: layer0Mask
            invert: true
            z: 0
        }

        Item {
            id: layer1Source
            anchors.fill: parent
            visible: false

            Digit {
                x: root.col1X
                y: root.row0Y
                text: root.d1
                color: root.colorDiagonalB
            }
        }

        Item {
            id: layer1Mask
            anchors.fill: parent
            visible: false

            Repeater {
                model: root.strokeOffsets
                Item {
                    id: strokeDel1
                    required property var modelData
                    anchors.fill: parent

                    Digit {
                        x: root.col0X + strokeDel1.modelData.dx
                        y: root.row1Y + strokeDel1.modelData.dy
                        text: root.d2
                        color: "black"
                    }
                    Digit {
                        x: root.col1X + strokeDel1.modelData.dx
                        y: root.row1Y + strokeDel1.modelData.dy
                        text: root.d3
                        color: "black"
                    }
                }
            }
        }

        OpacityMask {
            anchors.fill: parent
            source: layer1Source
            maskSource: layer1Mask
            invert: true
            z: 1
        }

        Item {
            id: layer2Source
            anchors.fill: parent
            visible: false

            Digit {
                x: root.col0X
                y: root.row1Y
                text: root.d2
                color: root.colorDiagonalB
            }
        }

        Item {
            id: layer2Mask
            anchors.fill: parent
            visible: false

            Repeater {
                model: root.strokeOffsets
                Item {
                    id: strokeDel2
                    required property var modelData
                    anchors.fill: parent

                    Digit {
                        x: root.col1X + strokeDel2.modelData.dx
                        y: root.row1Y + strokeDel2.modelData.dy
                        text: root.d3
                        color: "black"
                    }
                }
            }
        }

        OpacityMask {
            anchors.fill: parent
            source: layer2Source
            maskSource: layer2Mask
            invert: true
            z: 2
        }

        Digit {
            x: root.col1X
            y: root.row1Y
            text: root.d3
            color: root.colorDiagonalA
            z: 3
        }
    }
}