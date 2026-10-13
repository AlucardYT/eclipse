import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common

PageBase {
    id: root

    title: qsTr("Hyprland")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2



        NavRow {
            first: true
            icon: "data_object"
            text: qsTr("Variáveis")
            subtext: qsTr("Gerencie suas variáveis do Hyprland")
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            icon: "keyboard"
            text: qsTr("Atalhos")
            subtext: qsTr("Gerencie seus atalhos do Hyprland")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            last: true
            icon: "settings_suggest"
            text: qsTr("Configuração do usuário")
            subtext: qsTr("Opções de configuração avançadas")
            onClicked: root.nState.openSubPage(3)
        }
    }
}
