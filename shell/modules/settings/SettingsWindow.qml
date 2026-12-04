pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Scope {
    LazyLoader {
        active: SettingsUi.open

        FloatingWindow {
            id: win

            title: Tr.tr("Settings")
            color: "transparent"
            surfaceFormat.opaque: false

            implicitWidth: 1480
            implicitHeight: 900
            minimumSize.width: 760
            minimumSize.height: 520

            contentItem.Config.screen: screen.name
            contentItem.Tokens.screen: screen.name

            onVisibleChanged: {
                if (!visible)
                    SettingsUi.close();
            }

            SettingsPanel {
                anchors.fill: parent
                screen: win.screen
                radius: 0
                border.width: 0
                color: Colours.tPalette.m3surface
            }
        }
    }
}
