pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Route internet traffic through another device
ColumnLayout {
    id: root

    spacing: Tokens.spacing.small

    TsSection {
        text: Tailscale.currentExitNode ? Tr.tr("Nó de saída · %1").arg(Tailscale.currentExitNode.name) : Tr.tr("Nó de saída · nenhum")
    }

    StyledText {
        Layout.fillWidth: true
        visible: Tailscale.exitNodes.length === 0
        text: Tr.tr("Nenhum dispositivo da tailnet oferece nó de saída. Ative “Ser nó de saída” em um dispositivo e aprove no painel de admin.")
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.body.small
        wrapMode: Text.Wrap
    }

    ExitRow {
        visible: Tailscale.exitNodes.length > 0
        label: Tr.tr("Nenhum")
        detail: Tr.tr("Usa a sua própria conexão")
        icon: "public"
        selected: Tailscale.currentExitNode === null
        onPicked: Tailscale.setExitNode(null)
    }

    Repeater {
        model: ScriptModel {
            values: Tailscale.exitNodes
            objectProp: "id"
        }

        ExitRow {
            required property var modelData

            label: modelData.name
            detail: modelData.online ? (modelData.owner || modelData.ips[0]) : Tailscale.lastSeenText(modelData.lastSeen)
            icon: Tailscale.osIcon(modelData.os)
            selected: modelData.exitNode
            available: modelData.online
            onPicked: Tailscale.setExitNode(modelData)
        }
    }

    TsToggle {
        Layout.topMargin: Tokens.spacing.small
        visible: Tailscale.exitNodes.length > 0
        label: Tr.tr("Permitir acesso à rede local")
        description: Tr.tr("Acessa impressoras e outros aparelhos da rede local usando um nó de saída")
        isOn: Tailscale.prefs.exitNodeAllowLan ?? false
        busy: Tailscale.pending === "allowLan"
        onToggled: value => Tailscale.setPref("allowLan", "exit-node-allow-lan-access", value)
    }

    TsToggle {
        label: Tr.tr("Ser nó de saída")
        description: Tr.tr("Oferece este dispositivo como nó de saída (precisa aprovar no painel de admin)")
        isOn: Tailscale.prefs.advertiseExitNode ?? false
        busy: Tailscale.pending === "advertiseExit"
        onToggled: value => Tailscale.setPref("advertiseExit", "advertise-exit-node", value)
    }

    component ExitRow: RowLayout {
        id: exitRow

        required property string label
        property string detail
        property string icon
        property bool selected
        property bool available: true

        signal picked

        Layout.fillWidth: true
        Layout.rightMargin: Tokens.padding.extraSmall
        spacing: Tokens.spacing.small
        opacity: available ? 1 : 0.5

        MaterialIcon {
            text: exitRow.icon
            color: exitRow.selected ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            fill: exitRow.selected ? 1 : 0
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: exitRow.label
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: text
                text: exitRow.detail
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }

        StyledRadioButton {
            checked: exitRow.selected
            enabled: exitRow.available && Tailscale.pending === ""
            onClicked: {
                if (!exitRow.selected)
                    exitRow.picked();
                checked = Qt.binding(() => exitRow.selected);
            }
        }
    }
}
