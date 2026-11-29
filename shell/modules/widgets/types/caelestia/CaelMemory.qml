import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.services
import qs.modules.dashboard.performance as Perf

Item {
    id: root

    property var widgetInstance: null
    property bool isPreview: false
    property bool paused: false
    property bool isDragging: false

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    Perf.MemoryCard {
        id: card

        rim: false

        anchors.fill: parent

        color: Colours.tPalette.m3surface

        ServiceRef {
            service: Memory
        }
    }
}
