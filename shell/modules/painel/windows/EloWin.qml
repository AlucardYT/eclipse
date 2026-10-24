pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.components.widgets
import qs.services
import qs.i18n

// Elo · Device Link: lê $XDG_RUNTIME_DIR/elo/state.json (serviço Elo, por inotify) e manda
// ações por gapplication. Elo fechado = "Desconectado", sem custo nenhum.
ColumnLayout {
    id: root

    // um item por app (a notificação mais recente de cada)
    readonly property var apps: {
        const seen = {};
        const out = [];
        for (const n of Elo.notifs) {
            const k = n.pkg || n.app;
            if (!seen[k]) {
                seen[k] = true;
                out.push(n);
            }
        }
        return out;
    }

    spacing: Tokens.spacing.medium

    // mesmo cartão da aba Elo do dashboard
    EloHero {
        Layout.preferredWidth: 440
    }

    RowLayout {
        visible: Elo.connected
        spacing: Tokens.spacing.small

        IconTextButton {
            icon: "screen_share"
            text: Tr.tr("Espelhar")
            type: IconTextButton.Tonal
            isToggle: true
            checked: Elo.mirroring
            onClicked: Elo.mirror()
        }

        IconTextButton {
            icon: "upload_file"
            text: Tr.tr("Enviar arquivo")
            type: IconTextButton.Tonal
            onClicked: Elo.pickFiles()
        }

        IconTextButton {
            icon: "content_copy"
            text: Tr.tr("Copiar")
            type: IconTextButton.Tonal
            onClicked: Elo.sendClip()
        }
    }

    IconTextButton {
        visible: !Elo.running
        icon: "open_in_new"
        text: Tr.tr("Abrir o Elo")
        type: IconTextButton.Tonal
        onClicked: Elo.start()
    }

    // só a contagem das notificações do celular (com Não perturbe, ficam aqui e não pulam na tela)
    RowLayout {
        visible: Elo.connected
        spacing: Tokens.spacing.small

        MaterialIcon {
            text: Elo.notifs.length > 0 ? "notifications_unread" : "notifications"
            color: Elo.notifs.length > 0 ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            fill: Elo.notifs.length > 0 ? 1 : 0
            fontStyle: Tokens.font.icon.small
        }

        StyledText {
            text: Elo.notifs.length === 0 ? Tr.tr("Sem notificações") : Elo.notifs.length === 1 ? Tr.tr("1 notificação") : Tr.tr("%1 notificações").arg(Elo.notifs.length)
            font: Tokens.font.label.large
        }

        // ícones dos apps com notificação (um por app, empilhados)
        Row {
            Layout.leftMargin: Tokens.spacing.small
            spacing: -6

            Repeater {
                model: root.apps.slice(0, 7)

                delegate: StyledClippingRect {
                    id: appIcon

                    required property var modelData

                    implicitWidth: 24
                    implicitHeight: 24
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3surfaceContainerHighest
                    border.width: 2
                    border.color: Colours.palette.m3surface

                    Image {
                        id: appImg

                        anchors.fill: parent
                        anchors.margins: 2
                        source: appIcon.modelData.icon ? `file://${appIcon.modelData.icon}` : ""
                        sourceSize.width: 48
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }

                    StyledText {
                        anchors.centerIn: parent
                        visible: appImg.status !== Image.Ready
                        text: (appIcon.modelData.app ?? "?").charAt(0).toUpperCase()
                        font: Tokens.font.label.small
                    }
                }
            }

            StyledText {
                visible: root.apps.length > 7
                leftPadding: 10
                anchors.verticalCenter: parent.verticalCenter
                text: `+${root.apps.length - 7}`
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }
        }

        StyledText {
            visible: Notifs.dnd && Elo.notifs.length > 0
            text: Tr.tr("· silenciadas no jogo")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }
    }

    Item {
        implicitHeight: 1
    }
}
