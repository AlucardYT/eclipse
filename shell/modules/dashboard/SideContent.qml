pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.widgets.types.caelestia as Cael

Item {
    id: root

    required property ScreenState screenState
    property real maxHeight: 1000

    readonly property real cardWidth: 480
    readonly property real nonAnimWidth: implicitWidth
    readonly property real nonAnimHeight: implicitHeight

    implicitWidth: cardWidth + Tokens.padding.large * 2
    implicitHeight: Math.min(column.implicitHeight + Tokens.padding.large * 2, maxHeight)
    clip: true

    Flickable {
        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        contentHeight: column.implicitHeight
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: column

            width: root.cardWidth
            spacing: Tokens.spacing.medium

            Cael.CaelClockDigital {
                Layout.fillWidth: true
                color: Colours.tPalette.m3surfaceContainer
            }

            Cael.CaelForecast {
                Layout.fillWidth: true
                color: Colours.tPalette.m3surfaceContainer
            }

            Cael.CaelMediaH {
                Layout.fillWidth: true
                color: Colours.tPalette.m3surfaceContainer
            }

            Cael.CaelResourcesH {
                Layout.fillWidth: true
                color: Colours.tPalette.m3surfaceContainer
            }

            Cael.CaelCalendar {
                Layout.fillWidth: true
                color: Colours.tPalette.m3surfaceContainer
            }
        }
    }
}
