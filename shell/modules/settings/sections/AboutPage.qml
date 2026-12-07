import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.services
import qs.utils
import qs.modules.settings.common
import qs.i18n

PageBase {
    id: root

    readonly property int pluginCount: 3

    property string quickshellVersion
    property string cliVersion

    title: Tr.tr("About")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Process {
            running: true
            command: ["quickshell", "--version"]
            stdout: StdioCollector {
                onStreamFinished: root.quickshellVersion = text.trim().split(" ")[1] ?? ""
            }
        }

        Process {
            running: true
            command: ["sh", "-c", "eclipse --version 2>/dev/null"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const m = text.match(/eclipse-cli\S*\s+(\d+(?:\.\d+)*)/);
                    root.cliVersion = m ? m[1] : "";
                }
            }
        }

        ConnectedRect {
            Layout.fillWidth: true
            first: true
            last: true
            implicitHeight: hero.implicitHeight + Tokens.padding.extraLarge * 2

            ColumnLayout {
                id: hero

                property int clicks: 0

                anchors.centerIn: parent
                width: parent.width - Tokens.padding.largeIncreased * 2
                spacing: Tokens.spacing.small

                AnimatedLogo {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: implicitHeight
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    text: "Eclipse"
                    font: Tokens.font.headline.builders.large.width(110).build()
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    text: Tr.tr("by Alucard • based on Caelestia and Midnight")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                    opacity: 0.8
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: CUtils.version ? `v${CUtils.version}` : "…"
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.medium

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (GlobalConfig.general.developerMode) {
                                Toaster.toast(Tr.tr("Developer Options"), Tr.tr("Developer mode is already on."), "construction");
                                return;
                            }

                            hero.clicks++;
                            const remaining = 7 - hero.clicks;
                            if (remaining > 0 && remaining <= 4) {
                                Toaster.toast(Tr.tr("Developer Options"), Tr.tr("%1 steps away from developer mode.").arg(remaining), "construction");
                            } else if (remaining === 0) {
                                root.nState.justUnlockedDevMode = true;
                                GlobalConfig.general.developerMode = true;
                                Toaster.toast(Tr.tr("Developer Options"), Tr.tr("You are now a developer!"), "construction");
                            }
                        }
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("System")
        }

        InfoRow {
            first: true
            label: Tr.tr("Hostname")
            value: SysInfo.hostname
        }

        InfoRow {
            label: Tr.trCtx("Device", "system model name")
            value: SysInfo.device
        }

        InfoRow {
            label: Tr.tr("Distro")
            value: SysInfo.osPrettyName || SysInfo.osName
        }

        InfoRow {
            label: Tr.tr("Kernel")
            value: SysInfo.kernel
        }

        InfoRow {
            last: true
            label: Tr.tr("Firmware")
            value: SysInfo.firmware
        }

        SectionHeader {
            text: Tr.tr("Software")
        }

        InfoRow {
            first: true
            label: Tr.trCtx("Shell", "the eclipse shell itself, not a unix shell")
            value: CUtils.version || "…"
        }

        InfoRow {
            label: Tr.trCtx("CLI", "the eclipse command line tool")
            value: root.cliVersion || "…"
        }

        InfoRow {
            label: "Quickshell"
            value: root.quickshellVersion || "…"
        }

        InfoRow {
            last: true
            label: "Qt"
            value: CUtils.qtVersion || "…"
        }

        SectionHeader {
            text: Tr.tr("Credits")
        }

        Repeater {
            id: creditsRepeater

            model: [
                { title: "Caelestia", url: "https://github.com/caelestia-dots/shell", icon: "caelestia.svg" },
                { title: "Midnight", url: "https://github.com/dim-ghub/midnight-shell", icon: "midnight.svg" },
                { title: "illogical-impulse (end-4)", url: "https://github.com/end-4/dots-hyprland", icon: "ii.svg" },
                { title: "ii-p3drovfx", url: "https://github.com/P3DROVFX/ii-p3drovfx", icon: "ii-p3drovfx-icon.png" },
                { title: "Vacuited Shell", url: "https://github.com/vacuited/shell", icon: "vacuited.svg" },
                { title: "Quickshell", url: "https://quickshell.org", icon: "" },
                { title: "linux-wallpaperengine", url: "https://github.com/Almamu/linux-wallpaperengine", icon: "" },
                { title: "RePKG", url: "https://github.com/notscuffed/repkg", icon: "" },
                { title: "MacOS-Like", url: "https://github.com/Scrimas/MacOS-Like", icon: "" }
            ]

            ConnectedRect {
                id: credit

                required property var modelData
                required property int index

                Layout.fillWidth: true
                first: index === 0
                last: index === creditsRepeater.count - 1
                implicitHeight: creditRow.implicitHeight + Tokens.padding.medium * 2

                StateLayer {
                    onClicked: Qt.openUrlExternally(credit.modelData.url)
                }

                RowLayout {
                    id: creditRow

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.largeIncreased
                    spacing: Tokens.spacing.medium

                    StyledClippingRect {
                        visible: credit.modelData.icon !== ""
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: Tokens.rounding.medium
                        color: Colours.palette.m3surfaceContainerHighest

                        Image {
                            anchors.fill: parent
                            anchors.margins: 4
                            source: credit.modelData.icon ? Qt.resolvedUrl(`../../../assets/credits/${credit.modelData.icon}`) : ""
                            sourceSize.width: 80
                            sourceSize.height: 80
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: credit.modelData.title
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: credit.modelData.url.replace("https://", "")
                            color: Colours.palette.m3primary
                            font: Tokens.font.label.medium
                            elide: Text.ElideRight
                        }
                    }

                    MaterialIcon {
                        text: "open_in_new"
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Plugins")
        }

        InfoRow {
            first: true
            last: true
            label: Tr.tr("Loaded plugins")
            value: root.pluginCount.toString()
        }
    }
}
