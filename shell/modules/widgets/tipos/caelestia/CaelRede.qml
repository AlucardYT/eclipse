import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.components.widgets
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n
import qs.modules.dashboard.dash as Dash
import qs.modules.dashboard.performance as Perf

// Rede do Desempenho (download/upload com gráfico).
Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    Perf.NetworkCard {
        id: card

        // sem a linha de contorno: a borda é o próprio fundo, como nos widgets do ii
        rim: false

        anchors.fill: parent

        color: Colours.tPalette.m3surface

    }
}
