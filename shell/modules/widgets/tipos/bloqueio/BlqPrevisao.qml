import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Clima com a previsão por hora, do bloqueio.
Cartao {
    id: root

    color: "transparent"
    rim: false
    implicitWidth: 460
    implicitHeight: comp.implicitHeight

    L.WeatherInfo {
        id: comp

        anchors.left: parent.left
        anchors.right: parent.right
        rootHeight: 4000
    }
}
