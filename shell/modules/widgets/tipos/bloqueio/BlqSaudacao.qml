import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

// Saudação com o nome do usuário (bom dia / boa tarde / boa noite), sobre o fundo.
Cartao {
    id: root

    readonly property int hora: Time.hours
    readonly property string saudacao: hora < 5 ? Tr.tr("Boa noite") : hora < 12 ? Tr.tr("Bom dia") : hora < 18 ? Tr.tr("Boa tarde") : Tr.tr("Boa noite")

    color: "transparent"
    rim: false

    Ref {
        service: Time
    }
    implicitWidth: texto.implicitWidth + 32
    implicitHeight: texto.implicitHeight + 16

    StyledText {
        id: texto

        anchors.centerIn: parent
        text: `${root.saudacao}, ${Quickshell.env("USER")}`
        color: Colours.palette.m3onSurface
        font: Tokens.font.title.builders.large.size(Tokens.font.title.large.pointSize * 1.6).weight(Font.Medium).build()
    }
}
