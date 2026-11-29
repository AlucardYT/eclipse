import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.modules.dashboard.dash as Dash

CaelCard {
    id: root

    implicitWidth: Tokens.sizes.dashboard.weatherWidth
    implicitHeight: weather.implicitHeight
    radius: Tokens.rounding.extraLarge * 1.5

    Dash.SmallWeather {
        id: weather
    }
}
