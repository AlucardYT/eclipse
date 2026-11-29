import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.services
import qs.i18n
import qs.modules.dashboard.performance as Perf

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

        rim: false

        anchors.fill: parent

        color: Colours.tPalette.m3surface

        icon: "memory"
        label: Tr.tr("CPU")
        subLabel: Cpu.name
        usage: Cpu.percentage
        temperature: Cpu.temperature
        accent: Colours.palette.m3primary

        ServiceRef {
            service: Cpu
        }
    }
}
