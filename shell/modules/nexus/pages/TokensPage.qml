import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common

PageBase {
    id: root

    title: qsTr("Tokens do shell")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: TokenConfig.appearance.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Geral")
        }

        NavRow {
            first: true
            icon: "grid_view"
            text: qsTr("Arredondamento e espaçamento")
            subtext: qsTr("Ajuste margens externas, espaçamentos e arredondamento dos cantos")
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            icon: "format_size"
            text: qsTr("Tamanhos de fonte")
            subtext: qsTr("Defina a escala da tipografia da interface")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            icon: "space_dashboard"
            text: qsTr("Tamanhos da barra e do painel")
            subtext: qsTr("Ajuste a largura dos widgets da barra e dos blocos do painel")
            onClicked: root.nState.openSubPage(3)
        }

        NavRow {
            icon: "desktop_windows"
            text: qsTr("Tamanhos da janela e do bloqueio")
            subtext: qsTr("Altere as proporções da janela de configurações e da tela de bloqueio")
            onClicked: root.nState.openSubPage(4)
        }

        NavRow {
            last: true
            icon: "widgets"
            text: qsTr("Tamanhos dos elementos do shell")
            subtext: qsTr("Configure a grade do launcher, notificações, OSD e barras laterais")
            onClicked: root.nState.openSubPage(5)
        }
    }
}
