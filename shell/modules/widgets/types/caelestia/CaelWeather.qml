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

CaelCard {
    id: root

    implicitWidth: Tokens.sizes.dashboard.weatherWidth
    implicitHeight: weather.implicitHeight
    radius: Tokens.rounding.extraLarge * 1.5

    Dash.SmallWeather {
        id: weather

    }
}
