import QtQuick
import Quickshell
import qs.modules.widgets.ii
import qs.modules.background as Cael

AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: lyrics.implicitWidth
    implicitHeight: lyrics.implicitHeight

    Cael.DesktopLyrics {
        id: lyrics

        screen: Quickshell.screens.find(s => s.name === root.monitorName) ?? Quickshell.screens[0]
        wallpaper: null
        absX: 0
        absY: 0
    }
}
