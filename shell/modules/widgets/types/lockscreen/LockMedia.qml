import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

CaelCard {
    id: root

    color: "transparent"
    rim: false
    implicitWidth: 400
    implicitHeight: 240

    L.Media {
        anchors.fill: parent
        lock: null
    }
}
