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

// Player do dashboard (capa com progresso, título, artista e controles).
Cartao {
    id: root

    implicitWidth: Tokens.sizes.dashboard.mediaWidth
    implicitHeight: 440
    radius: Tokens.rounding.extraLarge * 2

    Dash.Media {
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
