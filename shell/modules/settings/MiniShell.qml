pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

Item {
    id: root

    required property ShellScreen screen
    property Item backdrop
    // Previews of desktop features hide the panels that would cover the wallpaper.
    property bool showDash: true
    property bool showDock: true

    readonly property real screenW: Math.max(1, screen?.width ?? 1920)
    readonly property real screenH: Math.max(1, screen?.height ?? 1080)
    readonly property real fit: Math.min(width / screenW, height / screenH)
    readonly property real offsetX: (width - screenW * fit) / 2
    readonly property real offsetY: (height - screenH * fit) / 2

    readonly property real flare: 24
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

    readonly property bool dockOn: showDock && Features.on("dock")
    readonly property string dockEdge: ShellExtras.dockEdge
    readonly property bool dockVertical: dockEdge === "left" || dockEdge === "right"
    readonly property bool dockAttached: !ShellExtras.dockIsland
    readonly property int dockCount: Math.max(3, DockSettings.pinnedApps.length + 2)
    readonly property real dockGap: dockAttached ? 0 : gap
    readonly property real dockSpacing: 16
    readonly property real dockPadding: 16
    readonly property real dockRoom: (dockVertical ? areaH : areaW) - dockGap * 2 - flare * 2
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

    readonly property bool dashOn: showDash && Features.on("dashboard")
    readonly property string dashEdge: ShellExtras.dashEdge
    readonly property real dashBaseW: 880
    readonly property real dashBaseH: 560
    readonly property real dashPush: dockOn && dockEdge === dashEdge ? dockThick + dockGap + gap : 0
    readonly property bool dashAttached: !ShellExtras.dashIsland && dashPush === 0
    readonly property real dashGap: dashAttached ? 0 : gap
    readonly property real dashSideRoom: dockOn && dockVertical ? dockThick + dockGap + gap : 0
    readonly property real dashScale: Math.max(0.1, Math.min(1, (areaW - 2 * dashSideRoom - 2 * flare) / dashBaseW, (areaH - dashPush - dashGap - gap) / dashBaseH))
    readonly property rect dashRect: {
        const w = dashBaseW * dashScale;
        const h = dashBaseH * dashScale;
        const x = areaX + (areaW - w) / 2;
        const y = dashEdge === "bottom" ? areaY + areaH - h - dashGap - dashPush : areaY + dashGap + dashPush;
        return Qt.rect(x, y, w, h);
    }

    readonly property color body: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.palette.m3surface
    readonly property bool blurred: Colours.transparency.enabled && backdrop !== null
    readonly property real bodyOpacity: Colours.transparency.enabled ? Colours.transparency.base : 1
    readonly property color card: Qt.alpha(Colours.palette.m3surfaceContainerHighest, Colours.transparency.enabled ? 0.75 : 1)
    readonly property color detail: Colours.palette.m3onSurfaceVariant
    readonly property color accent: Colours.palette.m3primary

    signal picked(page: string)

    function asset(name: string): string {
        return Quickshell.shellPath(`assets/minishell/${name}.png`);
    }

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

    ShaderEffectSource {
        id: backdropSource

        anchors.fill: parent
        visible: false
        sourceItem: root.blurred ? root.backdrop : null
        live: true
    }

    ShaderEffectSource {
        id: bodyMask

        anchors.fill: parent
        visible: false
        sourceItem: root.blurred ? bodies : null
        live: true
    }

    MultiEffect {
        anchors.fill: parent
        visible: root.blurred
        source: backdropSource
        blurEnabled: true
        blur: 1
        blurMax: Math.max(8, Math.round(64 * root.fit))
        blurMultiplier: 1
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: bodyMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    Item {
        anchors.fill: parent
        opacity: root.bodyOpacity
        layer.enabled: true

        Item {
            id: bodies

            anchors.fill: parent

        BlobGroup {
            id: frameGroup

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

        Item {
            x: root.offsetX
            y: root.offsetY
            width: root.screenW
            height: root.screenH
            scale: root.fit
            transformOrigin: Item.TopLeft

            Item {
                visible: root.dashOn
                x: root.dashRect.x
                y: root.dashRect.y

                Tinted {
                    x: root.dashAttached ? -root.flare * root.dashScale : 0
                    width: (root.dashBaseW + (root.dashAttached ? root.flare * 2 : 0)) * root.dashScale
                    height: root.dashBaseH * root.dashScale
                    tint: root.body
                    source: root.asset(root.dashAttached ? `dash-${root.dashEdge}-attached` : "dash-island")
                }
            }

            TintedBorder {
                readonly property bool flares: root.dockAttached

                visible: root.dockOn
                x: root.dockRect.x - (flares && !root.dockVertical ? root.flare : 0)
                y: root.dockRect.y - (flares && root.dockVertical ? root.flare : 0)
                width: root.dockRect.width + (flares && !root.dockVertical ? root.flare * 2 : 0)
                height: root.dockRect.height + (flares && root.dockVertical ? root.flare * 2 : 0)
                tint: root.body
                source: root.asset(flares ? `dock-${root.dockEdge}-attached` : root.dockVertical ? "dock-island-v" : "dock-island-h")
                border.left: !flares ? 28 : root.dockEdge === "left" ? 0 : root.dockEdge === "right" ? 28 : root.flare + 28
                border.right: !flares ? 28 : root.dockEdge === "right" ? 0 : root.dockEdge === "left" ? 28 : root.flare + 28
                border.top: !flares ? 28 : root.dockEdge === "top" ? 0 : root.dockEdge === "bottom" ? 28 : root.flare + 28
                border.bottom: !flares ? 28 : root.dockEdge === "bottom" ? 0 : root.dockEdge === "top" ? 28 : root.flare + 28
            }
        }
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

            readonly property real pad: root.barSize * 0.22
            readonly property string suffix: root.barVertical ? "-v" : ""

            x: root.barPos === "right" ? root.screenW - root.barSize : 0
            y: root.barPos === "bottom" ? root.screenH - root.barSize : 0
            width: root.barVertical ? root.barSize : root.screenW
            height: root.barVertical ? root.screenH : root.barSize

            Piece {
                id: barStart

                name: `bar-start${bar.suffix}`
                x: root.barVertical ? 0 : bar.pad
                y: root.barVertical ? bar.pad : 0
            }

            Piece {
                name: `bar-center${bar.suffix}`
                x: (bar.width - width) / 2
                y: (bar.height - height) / 2
            }

            Piece {
                name: `bar-end${bar.suffix}`
                x: root.barVertical ? 0 : bar.width - width - bar.pad
                y: root.barVertical ? bar.height - height - bar.pad : 0
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked("bar")
            }
        }

        Item {
            visible: root.dashOn
            x: root.dashRect.x
            y: root.dashRect.y
            width: root.dashRect.width
            height: root.dashRect.height

            Piece {
                name: root.dashEdge === "bottom" ? "dash-tabs-bottom" : "dash-tabs-top"
                width: parent.width
                height: parent.height
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked("panels")
            }
        }

        Item {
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

                    Tinted {
                        required property int index

                        width: root.dockItem
                        height: root.dockItem
                        tint: index === 0 ? root.accent : root.card
                        source: root.asset("dock-tile")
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

    component Tinted: Image {
        id: tinted

        property color tint

        smooth: true
        mipmap: true
        asynchronous: false
        layer.enabled: true
        layer.effect: Colouriser {
            sourceColor: "white"
            colorizationColor: Qt.rgba(tinted.tint.r, tinted.tint.g, tinted.tint.b, 1)
        }
        opacity: tint.a
    }

    component TintedBorder: BorderImage {
        id: tintedBorder

        property color tint

        smooth: true
        layer.enabled: true
        layer.effect: Colouriser {
            sourceColor: "white"
            colorizationColor: Qt.rgba(tintedBorder.tint.r, tintedBorder.tint.g, tintedBorder.tint.b, 1)
        }
        opacity: tint.a
    }

    component Piece: Item {
        id: piece

        required property string name

        implicitWidth: cardLayer.implicitWidth
        implicitHeight: cardLayer.implicitHeight

        Tinted {
            id: cardLayer

            anchors.fill: parent
            tint: root.card
            source: root.asset(`${piece.name}-card`)
        }

        Tinted {
            anchors.fill: parent
            tint: root.detail
            source: root.asset(`${piece.name}-detail`)
        }

        Tinted {
            anchors.fill: parent
            tint: root.accent
            source: root.asset(`${piece.name}-accent`)
        }
    }
}
