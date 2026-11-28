import QtQuick
import qs.modules.widgets.ii
import qs.modules.end4.ii.background.widgets.clock as E4

// O relógio do end-4 (cookie, mostrador, digital, estilo Eclipse, frase…) como widget.
// Usa as mesmas opções da página Nexus › Plano de fundo › Relógio end-4 (menos a posição,
// que aqui é a do widget). O relógio solto na área de trabalho continua ligado/desligado lá.
AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: relogio.implicitWidth
    implicitHeight: relogio.implicitHeight

    E4.ClockWidget {
        id: relogio

        // posição e arraste são da moldura do widget, não do end-4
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
