pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services

Variants {
    model: Screens.screens.filter(s => GlobalConfig.forScreen(s.name).background.enabled)

    StyledWindow {
        id: win

        required property ShellScreen modelData

        readonly property bool lyricsActive: Config.background.desktopLyrics.enabled
            && Config.background.desktopLyrics.overlay
            && !(GameMode.enabled && GlobalConfig.utilities.gameMode.disableDesktopLyrics)

        visible: lyricsActive

        screen: modelData
        name: "desktopLyricsOverlay"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}
        color: "transparent"
        surfaceFormat.opaque: false

        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        DesktopLyricsLoader {
            screen: win.modelData
            active: Config.background.desktopLyrics.enabled && Config.background.desktopLyrics.overlay && !(GameMode.enabled && GlobalConfig.utilities.gameMode.disableDesktopLyrics)
        }
    }
}
