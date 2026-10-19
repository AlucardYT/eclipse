import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets.widgetCanvas

AbstractWidget {
    id: root

    required property string configEntryName
    required property int screenWidth
    required property int screenHeight
    required property int scaledScreenWidth
    required property int scaledScreenHeight
    required property real wallpaperScale
    property bool visibleWhenLocked: false
    property var configEntry: Config.options.background.widgets[configEntryName]
    property string placementStrategy: configEntry.placementStrategy
    property real targetX: Math.max(0, Math.min(configEntry.x, scaledScreenWidth - width))
    property real targetY : Math.max(0, Math.min(configEntry.y, scaledScreenHeight - height))
    // "anchored": preso numa das 9 posições da tela (configEntry.anchor), a configEntry.margin px da borda.
    // A margem conta a partir da área livre (reservedArea = [esq, cima, dir, baixo] do Hyprland, ex.: barra do Caelestia)
    property var reservedArea: [0, 0, 0, 0]
    readonly property string anchor: configEntry.anchor ?? "topRight"
    readonly property real anchorMargin: configEntry.margin ?? 48
    readonly property real anchoredX: anchor.endsWith("Left") || anchor === "left" ? reservedArea[0] + anchorMargin
        : anchor.endsWith("Right") || anchor === "right" ? scaledScreenWidth - width - reservedArea[2] - anchorMargin
        : (reservedArea[0] + scaledScreenWidth - reservedArea[2] - width) / 2
    readonly property real anchoredY: anchor.startsWith("top") ? reservedArea[1] + anchorMargin
        : anchor.startsWith("bottom") ? scaledScreenHeight - height - reservedArea[3] - anchorMargin
        : (reservedArea[1] + scaledScreenHeight - reservedArea[3] - height) / 2
    readonly property real placedX: placementStrategy === "anchored" ? anchoredX : targetX
    readonly property real placedY: placementStrategy === "anchored" ? anchoredY : targetY
    x: placedX
    y: placedY
    visible: opacity > 0
    opacity: (GlobalStates.screenLocked && !visibleWhenLocked) ? 0 : 1
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }
    scale: (draggable && containsPress) ? 1.05 : 1
    Behavior on scale {
        animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
    }

    draggable: placementStrategy === "free"
    onReleased: {
        root.targetX = root.x;
        root.targetY = root.y;
        configEntry.x = root.targetX;
        configEntry.y = root.targetY;
    }

    property bool needsColText: false
    property color dominantColor: Appearance.colors.colPrimary
    property bool dominantColorIsDark: dominantColor.hslLightness < 0.5
    readonly property real adaptiveLightness: dominantColorIsDark ? 0.8 : 0.12
    property color colText: {
        const onNormalBackground = (GlobalStates.screenLocked && Config.options.lock.blur.enable)
        const adaptiveColor = ColorUtils.colorWithLightness(Appearance.colors.colPrimary, adaptiveLightness)
        return onNormalBackground ? Appearance.colors.colOnLayer0 : adaptiveColor;
    }

    // Quando o wallpaper é gerenciado pelo Caelestia, o wallpaperPath do end4 fica vazio: usa o do Caelestia
    readonly property string caelestiaWallpaperDir: `${Quickshell.env("HOME")}/.local/state/caelestia/wallpaper`
    FileView {
        id: caelestiaWallpaperFile
        path: `${root.caelestiaWallpaperDir}/path.txt`
        watchChanges: true
        onFileChanged: reload()
    }
    property string sourceWallpaperPath: Config.options.background.wallpaperPath || caelestiaWallpaperFile.text().trim()
    property bool usingCaelestiaWallpaper: Config.options.background.wallpaperPath === ""

    property bool wallpaperIsVideo: /\.(mp4|webm|mkv|avi|mov)$/i.test(sourceWallpaperPath)
    property string wallpaperPath: !wallpaperIsVideo ? sourceWallpaperPath
        : usingCaelestiaWallpaper ? `${caelestiaWallpaperDir}/thumbnail.jpg` : Config.options.background.thumbnailPath

    onWallpaperPathChanged: refreshPlacementIfNeeded()
    // Fixo/arrastável: a cor é medida embaixo do widget, então mede de novo quando ele muda de lugar ou tamanho
    readonly property bool samplesOwnRegion: placementStrategy === "free" || placementStrategy === "anchored"
    onPlacedXChanged: if (samplesOwnRegion) resampleTimer.restart()
    onPlacedYChanged: if (samplesOwnRegion) resampleTimer.restart()
    onWidthChanged: if (samplesOwnRegion) resampleTimer.restart()
    onHeightChanged: if (samplesOwnRegion) resampleTimer.restart()
    Timer {
        id: resampleTimer
        interval: 400
        onTriggered: root.refreshPlacementIfNeeded()
    }
    onPlacementStrategyChanged: refreshPlacementIfNeeded()
    Connections {
        target: Config
        function onReadyChanged() { refreshPlacementIfNeeded() }
    }
    function refreshPlacementIfNeeded() {
        if (!Config.ready) return;
        if ((root.placementStrategy === "free" || root.placementStrategy === "anchored") && !root.needsColText) return;
        if (root.wallpaperPath === "") return;
        leastBusyRegionProc.wallpaperPath = root.wallpaperPath;
        leastBusyRegionProc.running = false;
        leastBusyRegionProc.running = true;
    }
    Process {
        id: leastBusyRegionProc
        property string wallpaperPath: root.wallpaperPath
        // TODO: make these less arbitrary
        property int contentWidth: root.samplesOwnRegion && root.width > 0 ? Math.round(root.width / root.wallpaperScale) : 300
        property int contentHeight: root.samplesOwnRegion && root.height > 0 ? Math.round(root.height / root.wallpaperScale) : 300
        property int horizontalPadding: 200
        property int verticalPadding: 200
        command: [Quickshell.shellPath("scripts/images/least-busy-region-venv.sh") // Comments to force the formatter to break lines
            , "--screen-width", Math.round(root.scaledScreenWidth) //
            , "--screen-height", Math.round(root.scaledScreenHeight) //
            , "--width", contentWidth //
            , "--height", contentHeight //
            , "--horizontal-padding", horizontalPadding //
            , "--vertical-padding", verticalPadding //
            , wallpaperPath //
            , ...(root.placementStrategy === "mostBusy" ? ["--busiest"] : [])
            , ...(root.samplesOwnRegion ? ["--sample-x", Math.round(root.placedX / root.wallpaperScale) //
                , "--sample-y", Math.round(root.placedY / root.wallpaperScale)] : [])
            // "--visual-output",
        ]
        stdout: StdioCollector {
            id: leastBusyRegionOutputCollector
            onStreamFinished: {
                const output = leastBusyRegionOutputCollector.text;
                // console.log("[Background] Least busy region output:", output)
                if (output.length === 0) return;
                const parsedContent = JSON.parse(output);
                root.dominantColor = parsedContent.dominant_color || Appearance.colors.colPrimary;
                if (root.placementStrategy !== "leastBusy" && root.placementStrategy !== "mostBusy") return;
                root.targetX = parsedContent.center_x * root.wallpaperScale - root.width / 2;
                root.targetY  = parsedContent.center_y * root.wallpaperScale - root.height / 2;
            }
        }
    }
}

