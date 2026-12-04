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

    readonly property real screenW: Math.max(1, screen?.width ?? 1920)
    readonly property real screenH: Math.max(1, screen?.height ?? 1080)
    readonly property real fit: Math.min(width / screenW, height / screenH)
    readonly property real offsetX: (width - screenW * fit) / 2
    readonly property real offsetY: (height - screenH * fit) / 2

    readonly property real border: Config.border.thickness
    readonly property real barSize: 60
    readonly property string barPos: Config.bar.position
    readonly property bool barVertical: barPos === "left" || barPos === "right"
    readonly property real gap: ShellExtras.islandGap

    readonly property real leftIn: barPos === "left" ? barSize : border
    readonly property real rightIn: barPos === "right" ? barSize : border
    readonly property real topIn: barPos === "top" ? barSize : border
    readonly property real bottomIn: barPos === "bottom" ? barSize : border

    readonly property real areaX: leftIn
    readonly property real areaY: topIn
    readonly property real areaW: screenW - leftIn - rightIn
    readonly property real areaH: screenH - topIn - bottomIn

    readonly property bool dockOn: Features.on("dock")
    readonly property string dockEdge: ShellExtras.dockEdge
    readonly property bool dockVertical: dockEdge === "left" || dockEdge === "right"
    readonly property int dockCount: Math.max(3, DockSettings.pinnedApps.length + 2)
    readonly property real dockGap: ShellExtras.dockIsland ? gap : 0
    readonly property real dockSpacing: 16
    readonly property real dockPadding: 16
    readonly property real dockRoom: (dockVertical ? areaH : areaW) - dockGap * 2
    readonly property real dockItem: Math.min(60, (dockRoom - dockPadding * 2 - (dockCount - 1) * dockSpacing) / dockCount)
    readonly property real dockSpan: dockPadding * 2 + dockCount * dockItem + (dockCount - 1) * dockSpacing
    readonly property real dockThick: dockItem + dockPadding * 2
    readonly property rect dockRect: {
        const w = dockVertical ? dockThick : dockSpan;
        const h = dockVertical ? dockSpan : dockThick;
        const x = dockEdge === "left" ? areaX + dockGap : dockEdge === "right" ? areaX + areaW - w - dockGap : areaX + (areaW - w) / 2;
        const y = dockEdge === "top" ? areaY + dockGap : dockEdge === "bottom" ? areaY + areaH - h - dockGap : areaY + (areaH - h) / 2;
        return Qt.rect(x, y, w, h);
    }

    readonly property bool dashOn: Features.on("dashboard")
    readonly property string dashEdge: ShellExtras.dashEdge
    readonly property real dashGap: ShellExtras.dashIsland ? gap : 0
    readonly property real dashBaseW: 880
    readonly property real dashBaseH: 560
    readonly property real dashPush: dockOn && dockEdge === dashEdge ? dockThick + Math.max(dockGap, gap) : 0
    readonly property real dashSideRoom: dockOn && dockVertical ? dockThick + dockGap + gap : 0
    readonly property real dashScale: Math.max(0.1, Math.min(1, (areaW - 2 * dashSideRoom) / dashBaseW, (areaH - dashPush - dashGap - gap) / dashBaseH))
    readonly property rect dashRect: {
        const w = dashBaseW * dashScale;
        const h = dashBaseH * dashScale;
        const x = areaX + (areaW - w) / 2;
        const y = dashEdge === "bottom" ? areaY + areaH - h - dashGap - dashPush : areaY + dashGap + dashPush;
        return Qt.rect(x, y, w, h);
    }

    readonly property color body: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.palette.m3surface
    readonly property real bodyOpacity: Colours.transparency.enabled ? Colours.transparency.base : 1
    readonly property color card: Qt.alpha(Colours.palette.m3surfaceContainerHighest, Colours.transparency.enabled ? 0.75 : 1)
    readonly property color detail: Colours.palette.m3onSurfaceVariant
    readonly property color accent: Colours.palette.m3primary

    signal picked(page: string)

    function toLocal(r: rect): rect {
        return Qt.rect(offsetX + r.x * fit, offsetY + r.y * fit, r.width * fit, r.height * fit);
    }

    function intersects(a: rect, b: rect): bool {
        return a.x < b.x + b.width && b.x < a.x + a.width && a.y < b.y + b.height && b.y < a.y + a.height;
    }

    function freeSpot(w: real, h: real, margin: real): point {
        const l = offsetX + leftIn * fit + margin;
        const t = offsetY + topIn * fit + margin;
        const r = offsetX + (screenW - rightIn) * fit - margin - w;
        const b = offsetY + (screenH - bottomIn) * fit - margin - h;
        if (r < l || b < t)
            return Qt.point(-1, -1);
        const taken = [];
        if (dashOn)
            taken.push(toLocal(dashRect));
        if (dockOn)
            taken.push(toLocal(dockRect));
        const spots = [Qt.point(r, b), Qt.point(r, t), Qt.point(l, b), Qt.point(l, t)];
        for (const p of spots) {
            const box = Qt.rect(p.x - margin / 2, p.y - margin / 2, w + margin, h + margin);
            if (!taken.some(x => intersects(box, x)))
                return p;
        }
        return Qt.point(-1, -1);
    }

    clip: true

    Item {
        anchors.fill: parent
        opacity: root.bodyOpacity

        BlobGroup {
            id: frameGroup

            color: root.body
            smoothing: Config.border.smoothing * root.fit
        }

        BlobGroup {
            id: islandGroup

            color: root.body
            smoothing: Config.border.smoothing * root.fit
        }

        BlobInvertedRect {
            x: root.offsetX
            y: root.offsetY
            width: root.screenW * root.fit
            height: root.screenH * root.fit
            group: frameGroup
            radius: Config.border.rounding * root.fit
            borderLeft: root.leftIn * root.fit
            borderRight: root.rightIn * root.fit
            borderTop: root.topIn * root.fit
            borderBottom: root.bottomIn * root.fit
        }

        BlobRect {
            readonly property rect box: root.toLocal(root.dashRect)

            group: ShellExtras.dashIsland ? islandGroup : frameGroup
            visible: root.dashOn
            deformScale: 0
            radius: Tokens.rounding.extraLarge * 1.4 * root.dashScale * root.fit
            x: box.x
            y: box.y
            implicitWidth: box.width
            implicitHeight: box.height
        }

        BlobRect {
            readonly property rect box: root.toLocal(root.dockRect)

            group: ShellExtras.dockIsland ? islandGroup : frameGroup
            visible: root.dockOn
            deformScale: 0
            radius: Tokens.rounding.extraLarge * 1.4 * root.fit
            x: box.x
            y: box.y
            implicitWidth: box.width
            implicitHeight: box.height
        }
    }

    Item {
        id: canvas

        x: root.offsetX
        y: root.offsetY
        width: root.screenW
        height: root.screenH
        scale: root.fit
        transformOrigin: Item.TopLeft

        Item {
            id: bar

            readonly property real u: root.barSize
            readonly property real pad: u * 0.22

            x: root.barPos === "right" ? root.screenW - root.barSize : 0
            y: root.barPos === "bottom" ? root.screenH - root.barSize : 0
            width: root.barVertical ? root.barSize : root.screenW
            height: root.barVertical ? root.screenH : root.barSize

            Grid {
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
                    border.width: bar.u * 0.06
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

            visible: root.dashOn
            x: root.dashRect.x
            y: root.dashRect.y
            width: root.dashRect.width
            height: root.dashRect.height

            Item {
                width: root.dashBaseW
                height: root.dashBaseH
                scale: root.dashScale
                transformOrigin: Item.TopLeft

                Column {
                    id: dashCol

                    anchors.fill: parent
                    anchors.margins: root.dashBaseW * 0.035
                    spacing: root.dashBaseH * 0.04

                    Row {
                        id: tabs

                        width: parent.width
                        height: root.dashBaseH * 0.07

                        Repeater {
                            model: 6

                            Item {
                                required property int index

                                width: tabs.width / 6
                                height: tabs.height

                                StyledRect {
                                    anchors.centerIn: parent
                                    width: parent.width * 0.35
                                    height: parent.height * 0.35
                                    radius: Tokens.rounding.full
                                    color: parent.index === 0 ? root.accent : Qt.alpha(root.detail, 0.6)
                                }
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        height: parent.height - tabs.height - dashCol.spacing
                        spacing: root.dashBaseW * 0.02

                        Column {
                            width: parent.width * 0.72
                            height: parent.height
                            spacing: root.dashBaseH * 0.035

                            Row {
                                width: parent.width
                                height: parent.height * 0.32
                                spacing: root.dashBaseW * 0.02

                                Tile {
                                    width: parent.width * 0.44
                                    height: parent.height

                                    StyledRect {
                                        anchors.centerIn: parent
                                        width: parent.height * 0.45
                                        height: width
                                        radius: width / 2
                                        color: "transparent"
                                        border.width: width * 0.12
                                        border.color: root.detail
                                    }
                                }

                                Tile {
                                    width: parent.width * 0.54
                                    height: parent.height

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
                                id: lower

                                width: parent.width
                                height: parent.height * 0.64
                                spacing: root.dashBaseW * 0.02

                                Repeater {
                                    model: [0.18, 0.56, 0.22]

                                    Tile {
                                        id: lowerTile

                                        required property real modelData
                                        required property int index

                                        width: (lower.width - lower.spacing * 2) * modelData
                                        height: lower.height

                                        Grid {
                                            visible: lowerTile.index === 1
                                            anchors.centerIn: parent
                                            columns: 7
                                            spacing: parent.width * 0.07

                                            Repeater {
                                                model: 35

                                                StyledRect {
                                                    required property int index

                                                    width: root.dashBaseW * 0.008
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

                        Tile {
                            width: parent.width * 0.26
                            height: parent.height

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
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked("panels")
            }
        }

        Item {
            id: dock

            visible: root.dockOn
            x: root.dockRect.x
            y: root.dockRect.y
            width: root.dockRect.width
            height: root.dockRect.height

            Grid {
                anchors.centerIn: parent
                columns: root.dockVertical ? 1 : root.dockCount
                spacing: root.dockSpacing

                Repeater {
                    model: root.dockCount

                    StyledRect {
                        required property int index

                        width: root.dockItem
                        height: root.dockItem
                        radius: Tokens.rounding.normal * 1.6 * root.dockItem / 60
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

    component Tile: StyledRect {
        radius: Tokens.rounding.large * 1.6
        color: root.card
    }
}
