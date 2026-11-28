import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
import qs.modules.lock as L
import "../caelestia"

import "../../../lock/center" as LC

// O relógio grande do bloqueio, com a data embaixo, direto sobre o fundo (sem cartão).
Cartao {
    id: root

    color: "transparent"
    rim: false

    Ref {
        service: Time
    }
    implicitWidth: coluna.implicitWidth + 32
    implicitHeight: coluna.implicitHeight + 16

    Column {
        id: coluna

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        LC.Clock {
            anchors.horizontalCenter: parent.horizontalCenter
            centerScale: 1.4
        }

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.format(Tr.trCtx("dddd • d MMM", "date format")).toUpperCase()
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.builders.large.weight(Font.DemiBold).build()
        }
    }
}
