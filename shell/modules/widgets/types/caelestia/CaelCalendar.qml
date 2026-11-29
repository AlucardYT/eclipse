import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.modules.dashboard.dash as Dash

CaelCard {
    id: root

    implicitWidth: 400
    implicitHeight: cal.implicitHeight

    Dash.Calendar {
        id: cal

        screenState: root.screenState
    }
}
