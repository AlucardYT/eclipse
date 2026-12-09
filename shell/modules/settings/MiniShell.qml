pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Eclipse.Blobs
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.bar as BarMod
import qs.modules.dashboard as DashMod
import qs.modules.dock as DockMod

// The real bar, dashboard and dock, built on a screen-sized canvas and shown shrunk.
// Everything is drawn at its own size into a texture first, so blob shaders, text and
// icons keep their real proportions and the scaling happens once, on finished pixels.
Item {
    id: root

    required property ShellScreen screen
    property Item backdrop
    // Previews of desktop features hide the panels that would cover the wallpaper.
    property bool showDash: true
    property bool showDock: true
    // Just the bar's edge of the screen, in three readable cuts (its start, middle and
    // end) instead of the whole screen shrunk.
    property bool strip: false
    // Off-screen previews keep their last picture instead of redrawing.
    property bool live: true
    // The modules are built the first time the preview is seen, then kept.
    property bool built: live

    onLiveChanged: if (live)
        built = true

    readonly property real screenW: Math.max(1, screen?.width ?? 1920)
    readonly property real screenH: Math.max(1, screen?.height ?? 1080)
    readonly property real fit: Math.min(width / screenW, height / screenH)
    readonly property real offsetX: (width - screenW * fit) / 2
    readonly property real offsetY: (height - screenH * fit) / 2
    // Texture resolution: full size for big cards, half size for thumbnails.
    readonly property real quality: Math.max(0.5, Math.min(1, fit * 2.5))

    readonly property bool islands: GlobalConfig.appearance.islands
    readonly property real border: Config.border.thickness
    readonly property real barSize: Tokens.sizes.bar.innerWidth + Math.max(Tokens.padding.small, border) * 2
    readonly property real barReserve: barSize + (islands ? Tokens.spacing.extraLarge : 0)
    readonly property string barPos: Config.bar.position
    readonly property bool barVertical: barPos === "left" || barPos === "right"
    readonly property real gap: ShellExtras.islandGap

    readonly property real leftIn: barPos === "left" ? barReserve : border
    readonly property real rightIn: barPos === "right" ? barReserve : border
    readonly property real topIn: barPos === "top" ? barReserve : border
    readonly property real bottomIn: barPos === "bottom" ? barReserve : border

    readonly property real areaX: leftIn
    readonly property real areaY: topIn
    readonly property real areaW: screenW - leftIn - rightIn
    readonly property real areaH: screenH - topIn - bottomIn

    readonly property bool dockOn: showDock && Features.on("dock")
    readonly property string dockEdge: ShellExtras.dockEdge
    readonly property bool dockVertical: dockEdge === "left" || dockEdge === "right"
    readonly property real dockGap: ShellExtras.dockIsland ? gap : 0
    readonly property real dockThick: dockVertical ? dock.width : dock.height
    readonly property rect dockRect: Qt.rect(dock.x, dock.y, dock.width, dock.height)

    readonly property bool dashOn: showDash && Features.on("dashboard")
    readonly property string dashEdge: ShellExtras.dashEdge
    readonly property real dashPush: dockOn && dockEdge === dashEdge ? dockThick + dockGap + gap : 0
    readonly property real dashGap: ShellExtras.dashIsland || dashPush > 0 ? gap : 0
    readonly property rect dashRect: Qt.rect(dash.x, dash.y, dash.width, dash.height)

    readonly property real stripThick: barReserve + 40
    readonly property real cropGap: 4
    readonly property real cropW: barVertical ? (width - cropGap * 2) / 3 : width
    readonly property real cropH: barVertical ? height : (height - cropGap * 2) / 3
    readonly property real cropScale: Math.max(0.1, Math.min(0.85, (barVertical ? cropW : cropH) / stripThick))

    // The part of the screen the cut at `index` shows, in screen units.
    function cropSource(index: int): rect {
        const w = Math.min(screenW, cropW / cropScale);
        const h = Math.min(screenH, cropH / cropScale);
        if (barVertical) {
            const y = [0, (screenH - h) / 2, screenH - h][index];
            return Qt.rect(barPos === "left" ? 0 : screenW - w, y, w, h);
        }
        const x = [0, (screenW - w) / 2, screenW - w][index];
        return Qt.rect(x, barPos === "top" ? 0 : screenH - h, w, h);
    }

    readonly property color body: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.palette.m3surface
    readonly property bool blurred: Colours.transparency.enabled && backdrop !== null
    readonly property real bodyOpacity: GlobalConfig.appearance.pitchBlack ? 1 : Colours.transparency.enabled ? Colours.transparency.base : 1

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

    // Redraws the shrunk picture. The modules stay hidden between pictures, so their
    // own animations never keep the window drawing; they show for two frames to be taken.
    property int framesLeft

    signal capture

    function refresh(): void {
        framesLeft = 2;
        capture();
    }

    Connections {
        target: root.framesLeft > 0 ? root.Window.window : null

        function onFrameSwapped(): void {
            if (--root.framesLeft > 0)
                root.capture();
        }
    }

    clip: true

    // Each picture costs a layout pass of every module, so the preview is redrawn when
    // something changes, once a minute for the clocks, and every second under the pointer.
    HoverHandler {
        id: pointer
    }

    Timer {
        running: root.live && root.built
        interval: pointer.hovered ? 1000 : 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Colours.palette
        enabled: root.live

        function onM3primaryChanged(): void {
            refreshSoon.restart();
        }

        function onM3surfaceChanged(): void {
            refreshSoon.restart();
        }
    }

    Connections {
        target: Wallpapers
        enabled: root.live && root.strip

        function onActualCurrentChanged(): void {
            refreshSoon.restart();
        }
    }

    Connections {
        target: Settings
        enabled: root.live

        function onChanged(): void {
            refreshSoon.restart();
        }
    }

    // Settings apply through bindings and layouts first; draw once they settle.
    Timer {
        id: refreshSoon

        interval: 250
        onTriggered: root.refresh()
    }

    // A screen state of its own, so the preview never opens or moves the real panels.
    ScreenState {
        id: previewState

        modelData: root.screen
        bar: true
        dock: true
        dashboard: true
    }

    // The wallpaper at screen size, for the strip's cuts (the whole-screen view uses the
    // card's own backdrop).
    Loader {
        id: wallNative

        width: root.screenW
        height: root.screenH
        active: root.strip

        sourceComponent: WallpaperView {
            playing: false
        }
    }

    // Panel bodies: the same blob frame and panel shapes the shell draws, at screen size.
    Item {
        id: bodies

        width: root.screenW
        height: root.screenH
        Config.screen: root.screen?.name ?? ""

        BlobGroup {
            id: blobGroup

            frame: bodies
            color: root.body
            smoothing: root.islands ? Math.max(Config.border.smoothing, Tokens.spacing.extraLarge * 1.5) : Config.border.smoothing
        }

        BlobGroup {
            id: islandGroup

            frame: bodies
            color: root.body
            smoothing: Config.border.smoothing
        }

        BlobInvertedRect {
            visible: !root.islands
            group: root.islands ? null : blobGroup
            x: -50
            y: -50
            width: root.screenW + 100
            height: root.screenH + 100
            radius: Config.border.rounding
            borderLeft: (root.barPos === "left" ? root.barSize : root.border) + 50
            borderRight: (root.barPos === "right" ? root.barSize : root.border) + 50
            borderTop: (root.barPos === "top" ? root.barSize : root.border) + 50
            borderBottom: (root.barPos === "bottom" ? root.barSize : root.border) + 50
        }

        BlobRect {
            visible: root.islands
            group: root.islands ? blobGroup : null
            x: bar.x
            y: bar.y
            implicitWidth: bar.width
            implicitHeight: bar.height
            radius: Tokens.rounding.extraLarge
        }

        BlobRect {
            readonly property bool island: ShellExtras.dashIsland

            visible: root.dashOn
            group: visible ? (island ? islandGroup : blobGroup) : null
            x: dash.x
            y: dash.y
            implicitWidth: dash.width
            implicitHeight: dash.height
            radius: Tokens.rounding.extraLarge
        }

        BlobRect {
            readonly property bool island: ShellExtras.dockIsland

            visible: root.dockOn
            group: visible ? (island ? islandGroup : blobGroup) : null
            x: dock.x
            y: dock.y
            implicitWidth: dock.width
            implicitHeight: dock.height
            radius: Tokens.rounding.extraLarge
        }
    }

    // The real modules, with input off: clicks go to the overlay below instead.
    Item {
        id: canvas

        width: root.screenW
        height: root.screenH
        enabled: false
        visible: root.framesLeft > 0
        Config.screen: root.screen?.name ?? ""

        Loader {
            id: bar

            active: root.built
            x: root.barPos === "right" ? root.screenW - root.barSize - (root.islands ? Tokens.spacing.extraLarge : 0) : root.islands && root.barPos === "left" ? Tokens.spacing.extraLarge : 0
            y: root.barPos === "bottom" ? root.screenH - root.barSize - (root.islands ? Tokens.spacing.extraLarge : 0) : root.islands && root.barPos === "top" ? Tokens.spacing.extraLarge : 0
            width: root.barVertical ? root.barSize : root.screenW - (root.islands ? Tokens.spacing.extraLarge * 2 : 0)
            height: root.barVertical ? root.screenH - (root.islands ? Tokens.spacing.extraLarge * 2 : 0) : root.barSize

            sourceComponent: BarMod.Bar {
                screen: root.screen
                screenState: previewState
                popouts: null
                fullscreen: false
            }
        }

        Loader {
            id: dash

            readonly property real w: item?.implicitWidth ?? 0
            readonly property real h: item?.implicitHeight ?? 0

            active: root.built && root.dashOn
            visible: active
            x: root.areaX + (root.areaW - w) / 2
            y: root.dashEdge === "bottom" ? root.areaY + root.areaH - h - root.dashGap - root.dashPush : root.areaY + root.dashGap + root.dashPush
            width: w
            height: h

            sourceComponent: DashMod.Content {
                screenState: previewState
                facePicker: null
                preview: true
            }
        }

        Loader {
            id: dock

            readonly property real w: item?.implicitWidth ?? 0
            readonly property real h: item?.implicitHeight ?? 0

            active: root.built && root.dockOn
            visible: active
            x: root.dockEdge === "left" ? root.areaX + root.dockGap : root.dockEdge === "right" ? root.areaX + root.areaW - w - root.dockGap : root.areaX + (root.areaW - w) / 2
            y: root.dockEdge === "top" ? root.areaY + root.dockGap : root.dockEdge === "bottom" ? root.areaY + root.areaH - h - root.dockGap : root.areaY + (root.areaH - h) / 2
            width: w
            height: h

            sourceComponent: DockMod.Content {
                screenState: previewState
                panels: null
            }
        }
    }

    // The wallpaper behind the panels, blurred where the bodies cover it.
    ShaderEffectSource {
        id: backdropSource

        anchors.fill: parent
        visible: false
        sourceItem: root.blurred && !root.strip ? root.backdrop : null
        live: root.live
    }

    MultiEffect {
        anchors.fill: parent
        visible: root.blurred && !root.strip
        source: backdropSource
        blurEnabled: true
        blur: 1
        blurMax: Math.max(8, Math.round(64 * root.fit))
        blurMultiplier: 1
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: bodyTex
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    Shrunk {
        id: bodyTex

        sourceItem: bodies
        opacity: root.bodyOpacity
    }

    Shrunk {
        id: contentTex

        sourceItem: canvas
    }

    Repeater {
        model: root.strip ? 3 : 0

        StyledClippingRect {
            id: crop

            required property int index
            readonly property rect src: root.cropSource(index)

            x: root.barVertical ? index * (root.cropW + root.cropGap) : 0
            y: root.barVertical ? 0 : index * (root.cropH + root.cropGap)
            width: root.cropW
            height: root.cropH
            radius: Tokens.rounding.small
            color: "transparent"

            Cut {
                sourceItem: wallNative
                src: crop.src
            }

            Cut {
                sourceItem: bodies
                src: crop.src
                opacity: root.bodyOpacity
            }

            Cut {
                sourceItem: canvas
                src: crop.src
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        visible: root.strip
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked("bar")
    }

    // Click targets in card space, over the shrunk modules.
    Item {
        visible: !root.strip
        x: root.offsetX
        y: root.offsetY
        width: root.screenW
        height: root.screenH
        scale: root.fit
        transformOrigin: Item.TopLeft

        MouseArea {
            x: bar.x
            y: bar.y
            width: bar.width
            height: bar.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("bar")
        }

        MouseArea {
            visible: root.dashOn
            x: dash.x
            y: dash.y
            width: dash.width
            height: dash.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("panels")
        }

        MouseArea {
            visible: root.dockOn
            x: dock.x
            y: dock.y
            width: dock.width
            height: dock.height
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked("panels")
        }
    }

    // A screen-sized item rendered at its own size, mipmapped and shown filling the card.
    component Shrunk: ShaderEffectSource {
        id: shrunk

        anchors.fill: parent
        hideSource: true
        live: false
        recursive: false
        smooth: true
        mipmap: true
        readonly property real k: root.fit > 0 ? 1 / root.fit : 0

        Connections {
            target: root
            enabled: !root.strip

            function onCapture(): void {
                shrunk.scheduleUpdate();
            }
        }

        visible: k > 0 && !root.strip
        sourceRect: Qt.rect(-root.offsetX * k, -root.offsetY * k, Math.max(1, root.width * k), Math.max(1, root.height * k))
        textureSize: Qt.size(Math.max(1, Math.ceil(root.width * k * root.quality)), Math.max(1, Math.ceil(root.height * k * root.quality)))
    }

    // One cut of a screen-sized item, drawn at its own size.
    component Cut: ShaderEffectSource {
        id: cut

        required property rect src

        anchors.fill: parent
        hideSource: true
        live: false
        smooth: true
        sourceRect: src
        textureSize: Qt.size(Math.max(1, Math.ceil(src.width)), Math.max(1, Math.ceil(src.height)))

        Connections {
            target: root

            function onCapture(): void {
                cut.scheduleUpdate();
            }
        }
    }
}
