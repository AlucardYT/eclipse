pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    required property ShellScreen screen
    required property HyprlandToplevel client

    Layout.preferredWidth: preview.implicitWidth + Tokens.padding.extraLargeIncreased
    Layout.fillHeight: true

    SurfaceClip {
        id: preview

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: label.top
        anchors.topMargin: Tokens.padding.large
        anchors.bottomMargin: Tokens.spacing.medium

        implicitWidth: view.implicitWidth

        radius: Tokens.rounding.medium

        Loader {
            asynchronous: true
            anchors.centerIn: parent
            active: !root.client

            sourceComponent: ColumnLayout {
                spacing: 0

                MaterialIcon {
                    Layout.alignment: Qt.AlignHCenter
                    text: "web_asset_off"
                    color: Colours.palette.m3outline
                    fontStyle: Tokens.font.icon.builders.extraLarge.scale(3).build()
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Tr.tr("Nenhuma janela ativa")
                    color: Colours.palette.m3outline
                    font: Tokens.font.body.builders.large.size(28).weight(Font.Medium).build()
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Tr.tr("Tente trocar para uma janela")
                    color: Colours.palette.m3outline
                    font: Tokens.font.body.large
                }
            }
        }

        SafeScreencopy {
            id: view

            anchors.fill: parent

            captureSource: {
                const client = root.client;
                if (!client || !client.wayland) return null; // qmllint disable unresolved-type
                const ipc = client.lastIpcObject;
                if (ipc) {
                    if (ipc.mapped === false || ipc.hidden) return null;
                    if (ipc.size && (ipc.size[0] <= 0 || ipc.size[1] <= 0)) return null;
                }
                return client.wayland;
            }
            live: visible

            constraintSize.width: (root.client && root.client.lastIpcObject?.size && root.client.lastIpcObject.size[1] > 0) ? parent.height * Math.min(root.screen.width / root.screen.height, root.client.lastIpcObject.size[0] / root.client.lastIpcObject.size[1]) : parent.height
            constraintSize.height: parent.height
        }
    }

    StyledText {
        id: label

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Tokens.padding.large

        width: parent.width - Tokens.padding.large * 2
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideMiddle
        animate: true
        text: {
            const client = root.client;
            if (!client)
                return Tr.tr("Nenhuma janela ativa");

            const mon = client.monitor;
            // TRANSLATORS: %1 = window title, %2 = monitor name, %3/%4 = x/y position in pixels
            return Tr.tr("%1 no monitor %2 em %3, %4").arg(client.title).arg(mon.name).arg(client.lastIpcObject.at[0]).arg(client.lastIpcObject.at[1]);
        }
    }
}
