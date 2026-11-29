import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.modules.dashboard.dash as Dash

CaelCard {
    id: root

    implicitWidth: Tokens.sizes.dashboard.mediaWidth
    implicitHeight: 440
    radius: Tokens.rounding.extraLarge * 2

    Dash.Media {
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
