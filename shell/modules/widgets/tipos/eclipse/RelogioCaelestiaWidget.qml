import QtQuick
import qs.modules.widgets.ii
import qs.modules.background as Cael
import qs.modules.end4.common as E4C
import qs.modules.end4.ii.background.widgets.clock as E4

// O relógio do Caelestia/Eclipse como widget, com a frase do end-4 embaixo quando ligada.
// Opções: Nexus › Plano de fundo › Relógio na área de trabalho (escala, cores, fundo, sombra)
// e a frase na página do relógio end-4.
AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: coluna.implicitWidth
    implicitHeight: coluna.implicitHeight

    Column {
        id: coluna

        spacing: 10

        Cael.DesktopClock {
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Loader {
            anchors.horizontalCenter: parent.horizontalCenter
            active: E4C.Config.options.background.widgets.clock.quote.enable && E4C.Config.options.background.widgets.clock.quote.text !== ""
            visible: active
            sourceComponent: E4.CookieQuote {}
        }
    }
}
