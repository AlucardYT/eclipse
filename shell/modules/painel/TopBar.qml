import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Barra do topo (estilo barra do Xbox): jogo focado + PID, hora, Não perturbe, fechar, encerrar jogo
Card {
    id: root

    signal killRequested

    implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.full

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        StyledRect {
            implicitWidth: 40
            implicitHeight: 40
            radius: Tokens.rounding.full
            color: Colours.palette.m3primary

            MaterialIcon {
                anchors.centerIn: parent
                text: "sports_esports"
                color: Colours.palette.m3onPrimary
                fill: 1
                fontStyle: Tokens.font.icon.medium
            }
        }

        ColumnLayout {
            Layout.maximumWidth: 280
            spacing: 0

            StyledText {
                Layout.maximumWidth: 280
                text: Painel.target ? (Painel.target.title || Painel.target.cls) : Tr.tr("Nenhuma janela focada")
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            StyledText {
                Layout.maximumWidth: 280
                text: Painel.target ? `${Painel.target.cls} · PID ${Painel.target.pid}` : Tr.tr("Jogo atual")
                color: Colours.palette.m3onSurfaceVariant
                font: Painel.target ? Tokens.font.mono.small : Tokens.font.label.small
                elide: Text.ElideRight
            }
        }

        StyledRect {
            implicitWidth: 1
            implicitHeight: 28
            color: Colours.palette.m3outlineVariant
        }

        StyledText {
            text: `${Time.hourStr}:${Time.minuteStr}`
            font: Tokens.font.title.medium
        }

        IconButton {
            icon: Notifs.dnd ? "notifications_off" : "notifications"
            type: IconButton.Tonal
            isToggle: true
            checked: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }

        IconTextButton {
            icon: "close"
            text: Tr.tr("Fechar")
            type: IconTextButton.Tonal
            onClicked: Painel.hide()
        }

        IconTextButton {
            icon: "power_settings_new"
            text: Tr.tr("Encerrar jogo")
            disabled: !Painel.target
            inactiveColour: Colours.palette.m3errorContainer
            inactiveOnColour: Colours.palette.m3onErrorContainer
            onClicked: root.killRequested()
        }
    }
}
