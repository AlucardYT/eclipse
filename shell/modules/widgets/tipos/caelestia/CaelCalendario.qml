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

// Calendário do dashboard (setas trocam o mês, clique volta pra hoje).
Cartao {
    id: root

    implicitWidth: 400
    implicitHeight: cal.implicitHeight

    Dash.Calendar {
        id: cal

        screenState: root.screenState
    }
}
