import QtQuick
import Quickshell
import Eclipse.Config
import qs.modules.lock as L
import "../caelestia"

CaelCard {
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
