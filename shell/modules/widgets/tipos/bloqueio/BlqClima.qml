import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Clima da tela de bloqueio (agora, sem a previsão) como widget.
Cartao {
    id: root

    color: "transparent"
    rim: false
    implicitWidth: 360
    implicitHeight: comp.implicitHeight

    L.WeatherInfo {
        id: comp

        anchors.left: parent.left
        anchors.right: parent.right
        rootHeight: 0
    }
}
