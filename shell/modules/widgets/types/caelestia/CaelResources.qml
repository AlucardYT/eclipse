import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.modules.dashboard.dash as Dash

CaelCard {
    id: root

    implicitWidth: rec.implicitWidth
    implicitHeight: 300
    radius: Tokens.rounding.large

    Dash.Resources {
        id: rec

        anchors.horizontalCenter: parent.horizontalCenter
    }
}
