import QtQuick
import qs.modules.widgets.ii
import qs.modules.end4.ii.background.widgets.clock as E4

AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: relogio.implicitWidth
    implicitHeight: relogio.implicitHeight

    E4.ClockWidget {
        id: relogio

        x: 0
        y: 0
        screenWidth: Screen.width
        screenHeight: Screen.height
        scaledScreenWidth: Screen.width
        scaledScreenHeight: Screen.height
        wallpaperScale: 1
        draggable: false
        acceptedButtons: Qt.NoButton
        hoverEnabled: false
        animateXPos: false
        animateYPos: false
        visibleWhenLocked: false
    }
}
