import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.services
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

        NavRow {
            icon: "dock_to_bottom"
            text: Tr.tr("Barra de tarefas")
            subtext: Config.bar.persistent ? Tr.tr("Sempre visível") : Config.bar.showOnHover ? Tr.tr("Mostrar ao passar o mouse") : Tr.tr("Mostrar ao arrastar")
            onClicked: root.nState.openSubPage(2)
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
            icon: "space_dashboard"
            text: Tr.tr("Dock")
            subtext: DockSettings.enabled ? Tr.trCtx("Ativado", "panel status") : Tr.trCtx("Desativado", "panel status")
            onClicked: root.nState.openSubPage(15)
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
