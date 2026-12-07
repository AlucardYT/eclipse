pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias firstBootLock: adapter.firstBootLock
    property alias introEnabled: adapter.introEnabled
    property alias introSound: adapter.introSound
    property alias modernSounds: adapter.modernSounds
    property alias autostart: adapter.autostart
    property alias dashElo: adapter.dashElo
    property alias dashEdge: adapter.dashEdge
    property alias dashIsland: adapter.dashIsland
    property alias dashPages: adapter.dashPages
    property alias dashHoverPage: adapter.dashHoverPage
    property alias dashPageKeys: adapter.dashPageKeys
    property alias dockIsland: adapter.dockIsland
    property alias dockEdge: adapter.dockEdge
    property alias islandGap: adapter.islandGap
    property alias eloBattery: adapter.eloBattery
    property alias eloNotifs: adapter.eloNotifs
    property alias eloMaxNotifs: adapter.eloMaxNotifs
    property alias eloShareButton: adapter.eloShareButton
    property alias eloMirrorButton: adapter.eloMirrorButton
    property alias eloOpenButton: adapter.eloOpenButton
    property alias eloWallpaper: adapter.eloWallpaper
    property alias cheatsheetCommands: adapter.cheatsheetCommands
    property alias cheatsheetHidden: adapter.cheatsheetHidden
    property alias cheatsheetFit: adapter.cheatsheetFit
    property alias mediaBgShapes: adapter.mediaBgShapes
    property alias mediaVisualiser: adapter.mediaVisualiser
    property alias mediaVisualiserBars: adapter.mediaVisualiserBars
    property alias mediaCoverRotate: adapter.mediaCoverRotate
    property alias mediaWavyProgress: adapter.mediaWavyProgress
    property alias mediaLyricGlow: adapter.mediaLyricGlow
    property alias mediaShowLyrics: adapter.mediaShowLyrics
    property alias mediaFullTitle: adapter.mediaFullTitle
    property alias lockClockStyle: adapter.lockClockStyle
    property alias lockBlur: adapter.lockBlur
    property alias lockSaturation: adapter.lockSaturation
    property alias lockDim: adapter.lockDim
    property alias lockFrameOpacity: adapter.lockFrameOpacity
    property alias lockSize: adapter.lockSize
    property alias lockTransition: adapter.lockTransition
    property alias autoMode: adapter.autoMode
    property alias lockWeather: adapter.lockWeather
    property alias lockFetch: adapter.lockFetch
    property alias lockMedia: adapter.lockMedia
    property alias lockResources: adapter.lockResources
    property alias lockNotifs: adapter.lockNotifs
    property alias wallBeatMode: adapter.wallBeatMode
    property alias wallBeatIntensity: adapter.wallBeatIntensity
    property alias wallBeatOnlyPlaying: adapter.wallBeatOnlyPlaying
    property alias parallaxZoom: adapter.parallaxZoom
    property alias parallaxDirection: adapter.parallaxDirection
    property alias barMediaShape: adapter.barMediaShape
    property alias parallaxInvert: adapter.parallaxInvert
    property alias parallaxWidgets: adapter.parallaxWidgets
    property alias parallaxWidgetsFactor: adapter.parallaxWidgetsFactor
    property alias parallaxWorkspaces: adapter.parallaxWorkspaces
    property alias parallaxSidebar: adapter.parallaxSidebar
    property alias parallaxDuration: adapter.parallaxDuration
    property alias pluginTailscale: adapter.pluginTailscale
    property alias wallBeatApps: adapter.wallBeatApps
    property alias launcherTabs: adapter.launcherTabs
    property alias launcherTabNames: adapter.launcherTabNames
    property alias launcherTabOrder: adapter.launcherTabOrder
    property alias launcherTabsHidden: adapter.launcherTabsHidden
    property alias soundTheme: adapter.soundTheme
    property alias soundGen: adapter.soundGen
    property alias notifSound: adapter.notifSound
    property alias sidebarBanner: adapter.sidebarBanner
    property alias sidebarBannerPath: adapter.sidebarBannerPath
    property alias sidebarQuick: adapter.sidebarQuick
    property alias sidebarCalendar: adapter.sidebarCalendar
    property alias sidebarControlesRecolhido: adapter.sidebarControlesRecolhido
    property alias sidebarControlesPagina: adapter.sidebarControlesPagina
    property alias sidebarBannerBlur: adapter.sidebarBannerBlur
    property alias utilitiesMes: adapter.utilitiesMes
    property alias utilitiesPagina: adapter.utilitiesPagina
    property bool bootHold: true

    Timer {
        running: root.bootHold
        interval: 10000
        onTriggered: root.bootHold = false
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/extras.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool firstBootLock: true
            property bool introEnabled: true
            property bool introSound: true
            property bool modernSounds: false
            property var autostart: []
            property bool dashElo: true
            property string dashEdge: "top"
            property bool dashIsland: false
            property var dashPages: []
            property int dashHoverPage: 0
            property var dashPageKeys: []
            property bool dockIsland: false
            property string dockEdge: "bottom"
            property int islandGap: 10
            property bool eloBattery: true
            property bool eloNotifs: true
            property int eloMaxNotifs: 4
            property bool eloShareButton: true
            property bool eloMirrorButton: true
            property bool eloOpenButton: true
            property bool eloWallpaper: true
            property bool cheatsheetCommands: true
            property var cheatsheetHidden: []
            property bool cheatsheetFit: true
            property bool mediaBgShapes: false
            property bool mediaVisualiser: true
            property int mediaVisualiserBars: 16
            property bool mediaCoverRotate: false
            property bool mediaWavyProgress: false
            property bool mediaLyricGlow: false
            property bool mediaShowLyrics: true
            property bool mediaFullTitle: false
            property string lockClockStyle: "split"
            property real lockBlur: 1
            property real lockSaturation: 0
            property real lockDim: 0
            property real lockFrameOpacity: 1
            property real lockSize: 1
            property string lockTransition: "spin"
            property bool autoMode: false
            property bool lockWeather: true
            property bool lockFetch: true
            property bool lockMedia: true
            property bool lockResources: true
            property bool lockNotifs: true
            property string wallBeatMode: "ambos"
            property real wallBeatIntensity: 1.0
            property bool wallBeatOnlyPlaying: true
            property real parallaxZoom: 1.3
            property string parallaxDirection: "horizontal"
            property string barMediaShape: "cookie"
            property bool parallaxInvert: false
            property bool parallaxWidgets: false
            property real parallaxWidgetsFactor: 1.2
            property int parallaxWorkspaces: 0
            property bool parallaxSidebar: true
            property int parallaxDuration: 600
            property bool pluginTailscale: true
            property var wallBeatApps: []
            property bool launcherTabs: true
            property bool launcherTabNames: true
            property var launcherTabOrder: []
            property var launcherTabsHidden: []
            property string soundTheme: ""
            property bool notifSound: true
            property string sidebarBanner: "wallpaper"
            property string sidebarBannerPath: ""
            property bool sidebarQuick: true
            property bool sidebarCalendar: true
            property bool sidebarControlesRecolhido: false
            property int sidebarControlesPagina: 0
            property real sidebarBannerBlur: 0.6
            property bool utilitiesMes: false
            property int utilitiesPagina: 0
            property var soundGen: ({ estilo: "gota", tom: -7, eco: 0.4, cauda: 0.6, volume: 1.0, ritmo: 1.0 })
        }
    }
}
