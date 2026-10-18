import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Tokens do shell")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: TokenConfig.appearance.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        NavRow {
            first: true
            icon: "grid_view"
            text: Tr.tr("Arredondamento e espaçamento")
            subtext: Tr.tr("Ajuste margens externas, espaçamentos e arredondamento dos cantos")
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            icon: "format_size"
            text: Tr.tr("Tamanhos de fonte")
            subtext: Tr.tr("Defina a escala da tipografia da interface")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "space_dashboard"
            text: Tr.tr("Tamanhos da barra e do painel")
            subtext: Tr.tr("Ajuste a largura dos widgets da barra e dos blocos do painel")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "desktop_windows"
            text: Tr.tr("Tamanhos da janela e do bloqueio")
            subtext: Tr.tr("Altere as proporções da janela de configurações e da tela de bloqueio")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            last: true
            icon: "widgets"
            text: Tr.tr("Tamanhos dos elementos do shell")
            subtext: Tr.tr("Configure a grade do launcher, notificações, OSD e barras laterais")
            onClicked: root.nState.openSubPage(5)
        }
    }
}
