import QtQuick.Layouts
import Caelestia.Config
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Elementos do plano de fundo")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Relógio único: estilos Caelestia, cookie e digital (página do end-4, índice 4).
        // A página antiga do relógio do Caelestia (índice 1) fica sem atalho
        NavRow {
            first: true
            icon: "schedule"
            text: Tr.tr("Relógio na área de trabalho")
            subtext: Tr.tr("Caelestia, cookie ou digital")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            icon: "lyrics"
            text: Tr.tr("Letras na área de trabalho")
            subtext: root.targetConfig.background.desktopLyrics.enabled ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "equalizer"
            text: Tr.tr("Visualizador no plano de fundo")
            subtext: root.targetConfig.background.visualiser.enabled ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            last: true
            icon: "graphic_eq"
            text: Tr.tr("Wallpaper no ritmo")
            subtext: ShellExtras.wallBeat ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(5)
        }

    }
}
