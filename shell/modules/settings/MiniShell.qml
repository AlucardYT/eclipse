pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen

    readonly property real k: width / Math.max(1, screen?.width ?? 1920)
    readonly property real border: Math.max(2, Config.border.thickness * k)
    readonly property real barSize: Math.max(10, 56 * k)
    readonly property string barPos: Config.bar.position
    readonly property bool barVertical: barPos === "left" || barPos === "right"
    readonly property real gap: Math.max(3, ShellExtras.islandGap * k)

    readonly property real leftIn: barPos === "left" ? barSize : border
    readonly property real rightIn: barPos === "right" ? barSize : border
    readonly property real topIn: barPos === "top" ? barSize : border
    readonly property real bottomIn: barPos === "bottom" ? barSize : border

    readonly property string dockEdge: ShellExtras.dockEdge
    readonly property bool dockVertical: dockEdge === "left" || dockEdge === "right"
    readonly property int dockCount: Math.max(3, DockSettings.pinnedApps.length + 2)
    readonly property real dockItem: 60 * k
    readonly property real dockPad: 18 * k
    readonly property real dockSpan: dockPad * 2 + dockCount * dockItem + (dockCount - 1) * 16 * k
    readonly property real dockThick: dockItem + dockPad * 2
    readonly property real dockGap: ShellExtras.dockIsland ? gap : 0

    readonly property string dashEdge: ShellExtras.dashEdge
    readonly property real dashW: 880 * k
    readonly property real dashH: 560 * k
    readonly property real dashGap: ShellExtras.dashIsland ? gap : 0
    readonly property bool dashShown: Features.on("dashboard")
    readonly property real dashPush: Features.on("dock") && dockEdge === dashEdge ? dockThick + dockGap : 0

    readonly property color body: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.palette.m3surface
    readonly property real bodyOpacity: Colours.transparency.enabled ? Colours.transparency.base : 1
    readonly property color card: Qt.alpha(Colours.palette.m3surfaceContainerHighest, Colours.transparency.enabled ? 0.75 : 1)
    readonly property color detail: Colours.palette.m3onSurfaceVariant
    readonly property color accent: Colours.palette.m3primary

    signal picked(page: string)

    Item {
        id: shapes

        anchors.fill: parent
        opacity: root.bodyOpacity

        BlobGroup {
            id: frameGroup

            color: root.body
            smoothing: Math.max(3, Config.border.smoothing * root.k)
        }

        BlobGroup {
            id: islandGroup

            color: root.body
            smoothing: Math.max(3, Config.border.smoothing * root.k)
        }

        BlobInvertedRect {
            anchors.fill: parent
            group: frameGroup
            radius: Math.max(4, Config.border.rounding * root.k)
            borderLeft: root.leftIn
            borderRight: root.rightIn
            borderTop: root.topIn
            borderBottom: root.bottomIn
        }

        BlobRect {
            group: ShellExtras.dashIsland ? islandGroup : frameGroup
            visible: root.dashShown
            radius: Tokens.rounding.extraLarge * root.k * 1.4
            implicitWidth: root.dashW
            implicitHeight: root.dashH
            x: dash.x
            y: dash.y
        }

        BlobRect {
            group: ShellExtras.dockIsland ? islandGroup : frameGroup
            visible: Features.on("dock")
            radius: Tokens.rounding.extraLarge * root.k * 1.4
            implicitWidth: dock.width
            implicitHeight: dock.height
            x: dock.x
            y: dock.y
        }
    }

    Item {
        id: bar

        x: root.barPos === "right" ? root.width - root.barSize : 0
        y: root.barPos === "bottom" ? root.height - root.barSize : 0
        width: root.barVertical ? root.barSize : root.width
        height: root.barVertical ? root.height : root.barSize

        readonly property real u: root.barSize
        readonly property real pad: u * 0.22

        Grid {
            id: barStart

            x: root.barVertical ? (bar.width - width) / 2 : bar.pad
            y: root.barVertical ? bar.pad : (bar.height - height) / 2
            columns: root.barVertical ? 1 : 3
            spacing: bar.u * 0.18
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter

            Dot {
                size: bar.u * 0.42
                colour: root.accent
            }

            Pill {
                long: bar.u * 2.6

                Grid {
                    anchors.centerIn: parent
                    columns: root.barVertical ? 1 : 5
                    spacing: bar.u * 0.14
                    horizontalItemAlignment: Grid.AlignHCenter
                    verticalItemAlignment: Grid.AlignVCenter

                    Repeater {
                        model: 5

                        StyledRect {
                            required property int index

                            width: root.barVertical || index > 0 ? bar.u * 0.16 : bar.u * 0.5
                            height: !root.barVertical || index > 0 ? bar.u * 0.16 : bar.u * 0.5
                            radius: Tokens.rounding.full
                            color: index === 0 ? root.accent : Qt.alpha(root.detail, 0.7)
                        }
                    }
                }
            }
        }

        Pill {
            x: (bar.width - width) / 2
            y: (bar.height - height) / 2
            long: bar.u * 2.2

            StyledRect {
                anchors.centerIn: parent
                width: root.barVertical ? bar.u * 0.12 : parent.width * 0.6
                height: root.barVertical ? parent.height * 0.6 : bar.u * 0.12
                radius: Tokens.rounding.full
                color: Qt.alpha(root.detail, 0.55)

                StyledRect {
                    width: root.barVertical ? parent.width : parent.width * 0.4
                    height: root.barVertical ? parent.height * 0.4 : parent.height
                    radius: Tokens.rounding.full
                    color: root.accent
                }
            }
        }

        Grid {
            x: root.barVertical ? (bar.width - width) / 2 : bar.width - width - bar.pad
            y: root.barVertical ? bar.height - height - bar.pad : (bar.height - height) / 2
            columns: root.barVertical ? 1 : 2
            spacing: bar.u * 0.18
            horizontalItemAlignment: Grid.AlignHCenter
            verticalItemAlignment: Grid.AlignVCenter

            Pill {
                long: bar.u * 1.9

                Grid {
                    anchors.centerIn: parent
                    columns: root.barVertical ? 1 : 3
                    spacing: bar.u * 0.16

                    Repeater {
                        model: 3

                        StyledRect {
                            width: bar.u * 0.22
                            height: width
                            radius: width / 2
                            color: Qt.alpha(root.detail, 0.8)
                        }
                    }
                }
            }

            StyledRect {
                width: bar.u * 0.36
                height: width
                radius: width / 2
                color: "transparent"
                border.width: Math.max(1, bar.u * 0.06)
                border.color: root.detail
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("bar")
        }
    }

    Item {
        id: dash

        visible: root.dashShown
        width: root.dashW
        height: root.dashH
        x: (root.width - width) / 2
        y: root.dashEdge === "bottom" ? root.height - root.bottomIn - height - root.dashGap - root.dashPush : root.topIn + root.dashGap + root.dashPush

        Column {
            id: dashCol

            anchors.fill: parent
            anchors.margins: dash.width * 0.035
            spacing: dash.height * 0.04

            Row {
                id: tabs

                width: parent.width
                height: dash.height * 0.07
                spacing: 0

                Repeater {
                    model: 6

                    Item {
                        required property int index

                        width: tabs.width / 6
                        height: tabs.height

                        StyledRect {
                            anchors.centerIn: parent
                            width: parent.width * 0.35
                            height: Math.max(2, parent.height * 0.35)
                            radius: Tokens.rounding.full
                            color: parent.index === 0 ? root.accent : Qt.alpha(root.detail, 0.6)
                        }
                    }
                }
            }

            Row {
                width: parent.width
                height: parent.height - tabs.height - dashCol.spacing
                spacing: dash.width * 0.02

                Column {
                    width: parent.width * 0.72
                    height: parent.height
                    spacing: dash.height * 0.035

                    Row {
                        width: parent.width
                        height: parent.height * 0.32
                        spacing: dash.width * 0.02

                        StyledRect {
                            width: parent.width * 0.44
                            height: parent.height
                            radius: Tokens.rounding.large * root.k * 1.6
                            color: root.card

                            StyledRect {
                                anchors.centerIn: parent
                                width: parent.height * 0.45
                                height: width
                                radius: width / 2
                                color: "transparent"
                                border.width: Math.max(1, width * 0.12)
                                border.color: root.detail
                            }
                        }

                        StyledRect {
                            width: parent.width * 0.54
                            height: parent.height
                            radius: Tokens.rounding.large * root.k * 1.6
                            color: root.card

                            StyledRect {
                                anchors.verticalCenter: parent.verticalCenter
                                x: parent.width * 0.1
                                width: parent.height * 0.6
                                height: width
                                radius: width / 2
                                color: root.accent
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        height: parent.height * 0.64
                        spacing: dash.width * 0.02

                        Repeater {
                            model: [0.18, 0.56, 0.22]

                            StyledRect {
                                required property real modelData
                                required property int index

                                width: (parent.width - dash.width * 0.04) * modelData
                                height: parent.height
                                radius: Tokens.rounding.large * root.k * 1.6
                                color: root.card

                                Grid {
                                    visible: parent.index === 1
                                    anchors.centerIn: parent
                                    columns: 7
                                    spacing: parent.width * 0.07

                                    Repeater {
                                        model: 35

                                        StyledRect {
                                            required property int index

                                            width: Math.max(1.5, dash.width * 0.008)
                                            height: width
                                            radius: width / 2
                                            color: index === 5 ? root.accent : Qt.alpha(root.detail, 0.7)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                StyledRect {
                    width: parent.width * 0.26
                    height: parent.height
                    radius: Tokens.rounding.large * root.k * 1.6
                    color: root.card

                    StyledRect {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height * 0.2
                        width: parent.width * 0.6
                        height: width
                        radius: width / 2
                        color: Qt.alpha(root.detail, 0.5)
                    }

                    StyledRect {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height * 0.78
                        width: parent.width * 0.3
                        height: parent.height * 0.08
                        radius: height / 2
                        color: root.accent
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("panels")
        }
    }

    Item {
        id: dock

        visible: Features.on("dock")
        width: root.dockVertical ? root.dockThick : root.dockSpan
        height: root.dockVertical ? root.dockSpan : root.dockThick
        x: root.dockEdge === "left" ? root.leftIn + root.dockGap : root.dockEdge === "right" ? root.width - root.rightIn - width - root.dockGap : (root.width - width) / 2
        y: root.dockEdge === "top" ? root.topIn + root.dockGap : root.dockEdge === "bottom" ? root.height - root.bottomIn - height - root.dockGap : (root.height - height) / 2

        Grid {
            anchors.centerIn: parent
            columns: root.dockVertical ? 1 : root.dockCount
            spacing: 16 * root.k

            Repeater {
                model: root.dockCount

                StyledRect {
                    required property int index

                    width: root.dockItem
                    height: root.dockItem
                    radius: Tokens.rounding.normal * root.k * 1.6
                    color: index === 0 ? root.accent : root.card
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("panels")
        }
    }

    component Dot: StyledRect {
        property real size
        property color colour

        width: size
        height: size
        radius: size / 2
        color: colour
    }

    component Pill: StyledRect {
        property real long

        width: root.barVertical ? root.barSize * 0.62 : long
        height: root.barVertical ? long : root.barSize * 0.62
        radius: Tokens.rounding.full
        color: root.card
    }
}
