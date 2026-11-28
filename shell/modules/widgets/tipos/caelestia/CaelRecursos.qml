import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.components.widgets
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n
import qs.modules.dashboard.dash as Dash
import qs.modules.dashboard.performance as Perf

// Anéis de CPU, memória e disco do dashboard.
Cartao {
    id: root

    implicitWidth: rec.implicitWidth
    implicitHeight: 300
    radius: Tokens.rounding.large

    Dash.Resources {
        id: rec

        anchors.horizontalCenter: parent.horizontalCenter
    }
}
