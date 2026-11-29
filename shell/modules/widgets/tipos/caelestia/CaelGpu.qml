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

// GPU do Desempenho (uso, temperatura e nome).
Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    Perf.HeroCard {
        id: card

        // sem a linha de contorno: a borda é o próprio fundo, como nos widgets do ii
        rim: false

        anchors.fill: parent

        color: Colours.tPalette.m3surface

        icon: "desktop_windows"
        label: Tr.tr("GPU")
        subLabel: Gpu.name || (Gpu.detecting ? Tr.tr("Detectando GPU...") : Tr.trCtx("Nenhum", "GPU name"))
        usage: Gpu.percentage
        temperature: Gpu.temperature
        accent: Colours.palette.m3secondary

        ServiceRef {
            service: Gpu
        }
    }
}
