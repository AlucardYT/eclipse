import QtQuick.Layouts
import Caelestia.Config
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

        NavRow {
            first: true
            icon: "schedule"
            text: Tr.tr("Relógio na área de trabalho")
            subtext: root.targetConfig.background.desktopClock.enabled ? Tr.tr("Ativado") : Tr.tr("Desativado")
            onClicked: root.nState.openSubPage(1)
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
            icon: "nest_clock_farsight_analog"
            text: Tr.tr("Relógio end-4")
            subtext: Tr.tr("Relógio cookie do end-4 (quickshell end4)")
            onClicked: root.nState.openSubPage(4)
        }
    }
}
