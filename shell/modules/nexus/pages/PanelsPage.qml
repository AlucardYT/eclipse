import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.services
import qs.modules.nexus
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Panels")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            icon: "dashboard"
            text: Tr.tr("Dashboard")
            subtext: Config.dashboard.enabled ? Tr.trCtx("Enabled", "panel status") : Tr.trCtx("Disabled", "panel status")
            onClicked: root.nState.openSubPage(1)
        }

        // barra e dock ficam no editor do visual (modules/editor)
        NavRow {
            icon: "brush"
            text: Tr.tr("Bar and dock")
            subtext: Tr.tr("In the look editor · Super+Alt+W")
            onClicked: {
                Editor.abrir("barra", "");
                Qt.callLater(() => WindowFactory.close());
            }
        }

        NavRow {
            icon: "apps"
            text: Tr.tr("Launcher")
            subtext: Config.launcher.enabled ? Tr.trCtx("Enabled", "panel status") : Tr.trCtx("Disabled", "panel status")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "dock_to_right"
            text: Tr.tr("Sidebar")
            subtext: Config.sidebar.enabled ? Tr.trCtx("Enabled", "panel status") : Tr.trCtx("Disabled", "panel status")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "keyboard"
            text: Tr.tr("Keybind cheatsheet")
            subtext: Tr.tr("Super + /")
            onClicked: root.nState.openSubPage(16)
        }

        NavRow {
            last: true
            icon: "construction"
            text: Tr.tr("Utilities")
            subtext: Config.utilities.enabled ? Tr.trCtx("Enabled", "panel status") : Tr.trCtx("Disabled", "panel status")
            onClicked: root.nState.openSubPage(5)
        }
    }
}
