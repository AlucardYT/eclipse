import QtQuick
import Quickshell
import Eclipse.Config
import qs.modules.lock as L
import "../caelestia"

CaelCard {
    id: root

    implicitWidth: 380
    implicitHeight: 320
    radius: Tokens.rounding.extraLarge

    L.NotifDock {
        lock: null
    }
}
