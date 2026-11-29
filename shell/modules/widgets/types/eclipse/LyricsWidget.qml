import QtQuick
import Quickshell
import qs.modules.widgets.ii
import qs.modules.background as Cael

AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: letras.implicitWidth
    implicitHeight: letras.implicitHeight

    Cael.DesktopLyrics {
        id: letras

        screen: Quickshell.screens.find(s => s.name === root.monitorName) ?? Quickshell.screens[0]
        wallpaper: null
        absX: 0
        absY: 0
    }
}
