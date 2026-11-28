pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Eclipse.Config
import Eclipse.I18n
import Eclipse.Services
import qs.components
import qs.components.effects
import qs.services
import qs.utils
import qs.i18n

// Mini fastfetch: logo e as linhas de sistema só com ícone (distro, kernel, Hyprland,
// ligado há).
Cartao {
    id: root

    property string hyprland: ""

    implicitWidth: conteudo.implicitWidth + Tokens.padding.large * 2
    implicitHeight: conteudo.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.extraLarge

    readonly property var linhas: [
        { icone: "deployed_code", rotulo: "os", valor: SysInfo.osPrettyName || SysInfo.osName },
        { icone: "settings", rotulo: "kernel", valor: SysInfo.kernel },
        { icone: "web_asset", rotulo: "wm", valor: root.hyprland ? `Hyprland ${root.hyprland}` : (SysInfo.wm || "Hyprland") },
        { icone: "schedule", rotulo: "uptime", valor: SysInfo.uptimeCompact || SysInfo.uptimeShort }
    ]

    // versão do Hyprland: lida ao abrir e a cada 10 min
    Process {
        id: procHypr

        command: ["hyprctl", "version", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.hyprland = JSON.parse(text).tag ?? "";
                } catch (e) {}
            }
        }
    }

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: 600000
        onTriggered: {
            procHypr.running = true;
        }
    }

    RowLayout {
        id: conteudo

        anchors.centerIn: parent
        spacing: Tokens.spacing.large

        // ---------- logo ----------
        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: Tokens.spacing.medium

            StyledRect {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 110
                implicitHeight: 110
                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainer

                Loader {
                    anchors.centerIn: parent
                    sourceComponent: SysInfo.isDefaultLogo ? logoEclipse : logoDistro
                }
            }
        }

        // ---------- linhas ----------
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Repeater {
                model: root.linhas

                RowLayout {
                    id: linha

                    required property var modelData

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: linha.modelData.icone
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.small
                    }

                    StyledText {
                        text: linha.modelData.valor || "…"
                        font: Tokens.font.body.medium
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    Component {
        id: logoEclipse

        Logo {
            implicitWidth: 64
            implicitHeight: 64
        }
    }

    Component {
        id: logoDistro

        ColouredIcon {
            source: SysInfo.osLogo
            implicitSize: 64
            colour: Colours.palette.m3tertiary
        }
    }
}
