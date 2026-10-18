import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Hyprland")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2



        NavRow {
            first: true
            icon: "data_object"
            text: Tr.tr("Variáveis")
            subtext: Tr.tr("Gerencie suas variáveis do Hyprland")
            onClicked: root.nState.openSubPage(1)
        }

        NavRow {
            icon: "keyboard"
            text: Tr.tr("Atalhos")
            subtext: Tr.tr("Gerencie seus atalhos do Hyprland")
            onClicked: root.nState.openSubPage(2)
        }

        NavRow {
            last: true
            icon: "settings_suggest"
            text: Tr.tr("Configuração do usuário")
            subtext: Tr.tr("Opções de configuração avançadas")
            onClicked: root.nState.openSubPage(3)
        }
    }
}
