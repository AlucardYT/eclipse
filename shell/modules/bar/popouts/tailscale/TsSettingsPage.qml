pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Tailscale preferences, health warnings and widget settings
ColumnLayout {
    id: root

    spacing: Tokens.spacing.small

    TsSection {
        text: Tr.tr("Rede")
    }

    TsToggle {
        label: Tr.tr("Usar o DNS do Tailscale")
        description: Tr.tr("Nomes MagicDNS e o DNS da sua tailnet")
        isOn: Tailscale.prefs.acceptDns ?? true
        busy: Tailscale.pending === "acceptDns"
        onToggled: value => Tailscale.setPref("acceptDns", "accept-dns", value)
    }

    TsToggle {
        label: Tr.tr("Aceitar rotas de sub-rede")
        description: Tr.tr("Acessa sub-redes anunciadas por outros dispositivos")
        isOn: Tailscale.prefs.acceptRoutes ?? false
        busy: Tailscale.pending === "acceptRoutes"
        onToggled: value => Tailscale.setPref("acceptRoutes", "accept-routes", value)
    }

    TsToggle {
        label: Tr.tr("Escudo ativado")
        description: Tr.tr("Bloqueia todas as conexões vindas da tailnet")
        isOn: Tailscale.prefs.shieldsUp ?? false
        busy: Tailscale.pending === "shieldsUp"
        onToggled: value => Tailscale.setPref("shieldsUp", "shields-up", value)
    }

    TsToggle {
        label: Tr.tr("Tailscale SSH")
        description: Tr.tr("Roda o servidor Tailscale SSH neste dispositivo")
        isOn: Tailscale.prefs.runSsh ?? false
        busy: Tailscale.pending === "ssh"
        onToggled: value => Tailscale.setPref("ssh", "ssh", value)
    }

    TsSection {
        visible: Tailscale.health.length > 0
        text: Tr.tr("Avisos")
    }

    Repeater {
        model: Tailscale.health

        RowLayout {
            id: warning

            required property string modelData

            Layout.fillWidth: true
            Layout.rightMargin: Tokens.padding.extraSmall
            spacing: Tokens.spacing.small

            MaterialIcon {
                Layout.alignment: Qt.AlignTop
                text: "warning"
                color: Colours.palette.m3error
            }

            StyledText {
                Layout.fillWidth: true
                text: warning.modelData.replace(/(https:\/\/\S+)/g, "<a href=\"$1\">$1</a>")
                textFormat: Text.StyledText
                linkColor: Colours.palette.m3primary
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                wrapMode: Text.Wrap
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
        }
    }

    TsSection {
        text: Tr.tr("Widget")
    }

    TsToggle {
        label: Tr.tr("Notificações")
        description: Tr.tr("Conectar, desconectar e ações que falharam")
        isOn: Tailscale.settings.notifications
        onToggled: value => Tailscale.settings.notifications = value
    }

    Repeater {
        model: [
            [Tr.tr("Conta"), Tailscale.account || "–"],
            [Tr.tr("Tailnet"), Tailscale.tailnet?.Name ?? "–"],
            [Tr.tr("Sufixo DNS"), Tailscale.tailnet?.MagicDNSSuffix ?? "–"],
            [Tr.tr("Estado"), Tailscale.backendState],
            [Tr.tr("Controle"), Tailscale.isOperator ? Tr.tr("liberado para %1").arg(Tailscale.user) : Tr.tr("precisa de sudo")]
        ]

        RowLayout {
            id: info

            required property var modelData

            Layout.fillWidth: true
            Layout.rightMargin: Tokens.padding.extraSmall

            StyledText {
                Layout.preferredWidth: 80
                text: info.modelData[0]
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
            }

            StyledText {
                Layout.fillWidth: true
                text: info.modelData[1]
                font: Tokens.font.body.small
                elide: Text.ElideMiddle
            }
        }
    }
}
