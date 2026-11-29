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

CaelCard {
    id: root

    property string hyprland: ""

    implicitWidth: content.implicitWidth + Tokens.padding.large * 2
    implicitHeight: content.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.extraLarge

    readonly property var linhas: [
        { icone: "deployed_code", caption: "os", amount: SysInfo.osPrettyName || SysInfo.osName },
        { icone: "settings", caption: "kernel", amount: SysInfo.kernel },
        { icone: "web_asset", caption: "wm", amount: root.hyprland ? `Hyprland ${root.hyprland}` : (SysInfo.wm || "Hyprland") },
        { icone: "schedule", caption: "uptime", amount: SysInfo.uptimeCompact || SysInfo.uptimeShort }
    ]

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
        id: content

        anchors.centerIn: parent
        spacing: Tokens.spacing.large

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
                        text: linha.modelData.amount || "…"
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
