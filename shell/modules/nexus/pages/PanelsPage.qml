import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.services
import qs.modules.nexus
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Painéis")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        NavRow {
            first: true
            icon: "dashboard"
            text: Tr.tr("Painel")
            subtext: Config.dashboard.enabled ? Tr.trCtx("Ativado", "panel status") : Tr.trCtx("Desativado", "panel status")
            onClicked: root.nState.openSubPage(1)
        }

        // barra e dock ficam no editor do visual (modules/editor)
        NavRow {
            icon: "brush"
            text: Tr.tr("Barra e dock")
            subtext: Tr.tr("No editor do visual · Super+Alt+W")
            onClicked: {
                Editor.abrir("barra", "");
                Qt.callLater(() => WindowFactory.close());
            }
        }

        NavRow {
            icon: "apps"
            text: Tr.tr("Launcher")
            subtext: Config.launcher.enabled ? Tr.trCtx("Ativado", "panel status") : Tr.trCtx("Desativado", "panel status")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "dock_to_right"
            text: Tr.tr("Barra lateral")
            subtext: Config.sidebar.enabled ? Tr.trCtx("Ativado", "panel status") : Tr.trCtx("Desativado", "panel status")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "keyboard"
            text: Tr.tr("Cheatsheet de atalhos")
            subtext: Tr.tr("Super + /")
            onClicked: root.nState.openSubPage(16)
        }

        NavRow {
            last: true
            icon: "construction"
            text: Tr.tr("Utilitários")
            subtext: Config.utilities.enabled ? Tr.trCtx("Ativado", "panel status") : Tr.trCtx("Desativado", "panel status")
            onClicked: root.nState.openSubPage(5)
        }
    }
}
