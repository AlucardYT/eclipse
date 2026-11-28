import QtQuick
import Quickshell
import qs.modules.widgets.ii
import qs.modules.background as Cael

// As letras da música (Lyrics) como widget. Opções: Nexus › Plano de fundo › Letras na
// área de trabalho (escala, alinhamento, cores, fundo, sombra, esconder com tela cheia).
AbstractBackgroundWidget {
    id: root

    configEntryName: ""
    implicitWidth: letras.implicitWidth
    implicitHeight: letras.implicitHeight

    Cael.DesktopLyrics {
        id: letras

        screen: Quickshell.screens.find(s => s.name === root.monitorName) ?? Quickshell.screens[0]
        wallpaper: null // sem o wallpaper aqui: o fundo fica sem desfoque
        absX: 0
        absY: 0
    }
}
