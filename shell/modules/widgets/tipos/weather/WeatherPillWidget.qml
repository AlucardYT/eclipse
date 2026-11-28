import QtQuick
import QtQuick.Layouts

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "weather_pill"

    implicitWidth: 240
    implicitHeight: 120

    readonly property color cardBgColor: WidgetColorScheme.cardBgColor
    readonly property color textColorOnBg: WidgetColorScheme.textColorOnBg

    StyledDropShadow {
        id: shadowEffect
        target: mainContainer
        visible: Config.options.background.widgets.enableShadows ?? true
    }

    Rectangle {
        id: mainContainer
        anchors.fill: parent
        radius: Appearance.rounding.full
        color: WidgetColorScheme.tintBackground(root.cardBgColor)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 36
            spacing: 8

            MaterialSymbol {
                Layout.alignment: Qt.AlignVCenter
                text: WeatherIcons.getMaterialSymbol(Weather.data?.wCode ?? 113)
                fill: 1
                color: WidgetColorScheme.accentColor
                iconSize: 78
            }

            Item { Layout.fillWidth: true }

            StyledText {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                text: Weather.data?.temp ? Weather.data.temp.replace("°C", "°").replace("°F", "°") : ""
                color: root.textColorOnBg
                font.pixelSize: Appearance.font.pixelSize.huge * 1.9
                font.weight: Font.Bold
            }
        }
    }
}
