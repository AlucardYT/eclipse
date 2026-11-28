import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Recursos da tela de bloqueio (CPU, memória, disco, bateria) como widget.
Cartao {
    id: root

    color: "transparent"
    rim: false
    implicitWidth: 400
    implicitHeight: comp.implicitHeight

    L.Resources {
        id: comp

        anchors.left: parent.left
        anchors.right: parent.right
    }
}
