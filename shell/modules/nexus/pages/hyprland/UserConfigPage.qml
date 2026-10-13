import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    title: qsTr("Configuração do usuário")
    isSubPage: true

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Tokens.padding.extraSmall

        MaterialIcon {
            Layout.alignment: Qt.AlignHCenter
            text: "handyman"
            color: Colours.palette.m3outlineVariant
            fontStyle: Tokens.font.icon.extraLarge
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Página em construção")
            color: Colours.palette.m3outlineVariant
            font: Tokens.font.title.large
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Esta página estará disponível numa atualização futura.")
            color: Colours.palette.m3outlineVariant
            font: Tokens.font.body.large
        }
    }
}
