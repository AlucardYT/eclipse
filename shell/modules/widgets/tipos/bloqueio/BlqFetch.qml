import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Fetch da tela de bloqueio (logo, sistema, cores) como widget.
Cartao {
    id: root

    color: "transparent"
    rim: false
    implicitWidth: 400
    implicitHeight: comp.implicitHeight

    L.Fetch {
        id: comp

        anchors.left: parent.left
        anchors.right: parent.right
        rootHeight: 720
    }
}
