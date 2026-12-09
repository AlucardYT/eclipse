pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import M3Shapes
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.settings
import qs.modules.settings.common
import qs.i18n

PageBase {
    id: root

    readonly property int pluginCount: 3
    readonly property string repo: "https://github.com/AlucardYT/eclipse"
    readonly property int tileColumns: Math.max(1, Math.min(3, Math.floor(width / 300)))
    readonly property int creditColumns: width > 760 ? 2 : 1

    property string quickshellVersion
    property string cliVersion
    property int clicks: 0

    // Where each piece of Eclipse came from. "base" marks the projects it was forked from.
    readonly property var credits: [
        {
            title: "Caelestia",
            author: "soramanew",
            role: Tr.tr("Where Eclipse began: the shell it was forked from"),
            url: "https://github.com/caelestia-dots/shell",
            icon: "caelestia.svg",
            base: true
        },
        {
            title: "Midnight",
            author: "dim-ghub",
            role: Tr.tr("The fork in between, and much of today's code"),
            url: "https://github.com/dim-ghub/midnight-shell",
            icon: "midnight.svg",
            base: true
        },
        {
            title: "Vacuited Shell",
            author: "vacuited",
            role: Tr.tr("Synced lyrics and the karaoke on the desktop"),
            url: "https://github.com/vacuited/shell",
            icon: "vacuited.svg"
        },
        {
            title: "illogical-impulse",
            author: "end-4",
            role: Tr.tr("The desktop clock and many ideas"),
            url: "https://github.com/end-4/dots-hyprland",
            icon: "ii.svg"
        },
        {
            title: "ii-p3drovfx",
            author: "P3DROVFX",
            role: Tr.tr("Ideas and reference"),
            url: "https://github.com/P3DROVFX/ii-p3drovfx",
            icon: "ii-p3drovfx-icon.png"
        },
        {
            title: "MacOS-Like",
            author: "Scrimas",
            role: Tr.tr("Ideas and reference"),
            url: "https://github.com/Scrimas/MacOS-Like",
            icon: ""
        },
        {
            title: "Quickshell",
            author: "outfoxxed",
            role: Tr.tr("The toolkit everything here runs on"),
            url: "https://quickshell.org",
            icon: ""
        },
        {
            title: "linux-wallpaperengine",
            author: "Almamu",
            role: Tr.tr("Plays Wallpaper Engine wallpapers"),
            url: "https://github.com/Almamu/linux-wallpaperengine",
            icon: ""
        },
        {
            title: "RePKG",
            author: "notscuffed",
            role: Tr.tr("Opens Wallpaper Engine packages"),
            url: "https://github.com/notscuffed/repkg",
            icon: ""
        }
    ]

    readonly property var machine: [
        {
            icon: "dns",
            label: Tr.tr("Hostname"),
            value: SysInfo.hostname
        },
        {
            icon: "computer",
            label: Tr.trCtx("Device", "system model name"),
            value: SysInfo.device
        },
        {
            icon: "deployed_code",
            label: Tr.tr("Distro"),
            value: SysInfo.osPrettyName || SysInfo.osName
        },
        {
            icon: "memory",
            label: Tr.tr("Kernel"),
            value: SysInfo.kernel
        },
        {
            icon: "developer_board",
            label: Tr.tr("Firmware"),
            value: SysInfo.firmware
        },
        {
            icon: "extension",
            label: Tr.tr("Loaded plugins"),
            value: root.pluginCount.toString()
        }
    ]

    readonly property var versions: [
        {
            label: Tr.trCtx("Shell", "the eclipse shell itself, not a unix shell"),
            value: CUtils.version
        },
        {
            label: Tr.trCtx("CLI", "the eclipse command line tool"),
            value: root.cliVersion
        },
        {
            label: "Quickshell",
            value: root.quickshellVersion
        },
        {
            label: "Qt",
            value: CUtils.qtVersion
        }
    ]

    function report(): string {
        const lines = ["Eclipse"];
        for (const v of versions)
            lines.push(`${v.label}: ${v.value || "?"}`);
        for (const m of machine)
            if (m.value)
                lines.push(`${m.label}: ${m.value}`);
        return lines.join("\n");
    }

    function tapVersion(): void {
        if (GlobalConfig.general.developerMode) {
            Toaster.toast(Tr.tr("Developer Options"), Tr.tr("Developer mode is already on."), "construction");
            return;
        }
        clicks++;
        const remaining = 7 - clicks;
        if (remaining > 0 && remaining <= 4) {
            Toaster.toast(Tr.tr("Developer Options"), Tr.tr("%1 steps away from developer mode.").arg(remaining), "construction");
        } else if (remaining === 0) {
            root.nState.justUnlockedDevMode = true;
            GlobalConfig.general.developerMode = true;
            Toaster.toast(Tr.tr("Developer Options"), Tr.tr("You are now a developer!"), "construction");
        }
    }

    title: Tr.tr("About")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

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

        // The banner: the logo on a night sky, the name, every version as a pill.
        StyledClippingRect {
            id: banner

            Layout.fillWidth: true
            implicitHeight: Math.max(bannerRow.implicitHeight, 200) + Tokens.padding.extraLarge * 2
            radius: Tokens.rounding.extraLarge
            color: Qt.alpha(SettingsUi.accent, 0.08)

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: Qt.alpha(SettingsUi.accent, 0.16)
                    }

                    GradientStop {
                        position: 0.7
                        color: "transparent"
                    }
                }
            }

            // A big soft shape behind the text, like the category banners.
            MaterialShape {
                x: banner.width - width * 0.7
                y: -height * 0.25
                implicitSize: banner.height * 1.4
                shape: MaterialShape.Cookie12Sided
                color: Qt.alpha(SettingsUi.accent, 0.07)
            }

            RowLayout {
                id: bannerRow

                anchors.fill: parent
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.extraLarge

                // Night sky disc: the logo is light, so it always sits on dark.
                Rectangle {
                    Layout.preferredWidth: 180
                    Layout.preferredHeight: 180
                    Layout.alignment: Qt.AlignVCenter
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: "#1f2a44"
                        }

                        GradientStop {
                            position: 1
                            color: "#0b0f1c"
                        }
                    }
                    border.width: 4
                    border.color: Qt.alpha(SettingsUi.accent, 0.5)

                    AnimatedLogo {
                        anchors.centerIn: parent
                        scale: 0.78
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: Tr.tr("Your desktop, your way").toUpperCase()
                        font: Tokens.font.label.large
                        color: SettingsUi.accent
                    }

                    StyledText {
                        text: "Eclipse"
                        font: Tokens.font.headline.builders.large.width(110).build()
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("by Alucard • based on Caelestia and Midnight")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.large
                        wrapMode: Text.WordWrap
                    }

                    Flow {
                        Layout.fillWidth: true
                        Layout.topMargin: Tokens.spacing.small
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: root.versions

                            StyledRect {
                                id: pill

                                required property var modelData
                                required property int index

                                implicitWidth: pillRow.implicitWidth + Tokens.padding.large * 2
                                implicitHeight: 32
                                radius: Tokens.rounding.full
                                color: index === 0 ? SettingsUi.accent : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.8)

                                StateLayer {
                                    radius: pill.radius
                                    color: pill.index === 0 ? SettingsUi.onAccent : Colours.palette.m3onSurface
                                    // The old trick: tap the shell version seven times.
                                    onClicked: if (pill.index === 0)
                                        root.tapVersion()
                                }

                                Row {
                                    id: pillRow

                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.small

                                    StyledText {
                                        text: pill.modelData.label
                                        font: Tokens.font.label.large
                                        color: pill.index === 0 ? SettingsUi.onAccent : Colours.palette.m3onSurfaceVariant
                                    }

                                    StyledText {
                                        text: pill.modelData.value || "…"
                                        font.family: Tokens.font.label.large.family
                                        font.pointSize: Tokens.font.label.large.pointSize
                                        font.weight: Font.DemiBold
                                        color: pill.index === 0 ? SettingsUi.onAccent : Colours.palette.m3onSurface
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        Layout.topMargin: Tokens.spacing.medium
                        spacing: Tokens.spacing.small

                        IconTextButton {
                            icon: "code"
                            text: Tr.tr("Source code")
                            onClicked: Qt.openUrlExternally(root.repo)
                        }

                        IconTextButton {
                            icon: "content_copy"
                            text: Tr.tr("Copy details")
                            type: TextButton.Tonal
                            onClicked: {
                                Quickshell.execDetached(["wl-copy", "--", root.report()]);
                                Toaster.toast(Tr.tr("About"), Tr.tr("Versions and system details copied."), "content_copy");
                            }
                        }
                    }
                }
            }
        }

        SectionTitle {
            icon: "computer"
            text: Tr.tr("This computer")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: root.tileColumns
            columnSpacing: Tokens.spacing.medium
            rowSpacing: Tokens.spacing.medium

            Repeater {
                model: root.machine

                StyledRect {
                    id: tile

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: tileRow.implicitHeight + Tokens.padding.large * 2
                    radius: Tokens.rounding.large
                    color: SettingsUi.cardFill(false)
                    border.width: SettingsUi.cardStyle === "outlined" ? 1 : 0
                    border.color: SettingsUi.cardBorder(false, false)

                    RowLayout {
                        id: tileRow

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.large
                        spacing: Tokens.spacing.medium

                        StyledRect {
                            implicitWidth: 40
                            implicitHeight: 40
                            radius: Tokens.rounding.medium
                            color: Qt.alpha(SettingsUi.accent, 0.14)

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: tile.modelData.icon
                                color: SettingsUi.accent
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: tile.modelData.label
                                font: Tokens.font.label.medium
                                color: Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: tile.modelData.value || Tr.tr("Unknown")
                                font: Tokens.font.body.large
                                color: tile.modelData.value ? Colours.palette.m3onSurface : Colours.palette.m3outline
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        SectionTitle {
            icon: "favorite"
            text: Tr.tr("Made with the work of")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: root.creditColumns
            columnSpacing: Tokens.spacing.medium
            rowSpacing: Tokens.spacing.medium

            Repeater {
                model: root.credits

                StyledRect {
                    id: credit

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    implicitHeight: creditRow.implicitHeight + Tokens.padding.large * 2
                    radius: Tokens.rounding.large
                    color: SettingsUi.cardFill(false)
                    border.width: SettingsUi.cardStyle === "outlined" || credit.modelData.base ? 1 : 0
                    border.color: credit.modelData.base ? Qt.alpha(SettingsUi.accent, 0.4) : SettingsUi.cardBorder(false, false)

                    StateLayer {
                        radius: credit.radius
                        color: Colours.palette.m3onSurface
                        onClicked: Qt.openUrlExternally(credit.modelData.url)
                    }

                    RowLayout {
                        id: creditRow

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.large
                        spacing: Tokens.spacing.large

                        StyledClippingRect {
                            Layout.alignment: Qt.AlignTop
                            implicitWidth: 48
                            implicitHeight: 48
                            radius: Tokens.rounding.medium
                            color: credit.modelData.icon ? Colours.palette.m3surfaceContainerHighest : Qt.alpha(SettingsUi.accent, 0.14)

                            Image {
                                visible: credit.modelData.icon !== ""
                                anchors.fill: parent
                                anchors.margins: 5
                                source: credit.modelData.icon ? Qt.resolvedUrl(`../../../assets/credits/${credit.modelData.icon}`) : ""
                                sourceSize.width: 96
                                sourceSize.height: 96
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }

                            // No logo: the first letter, in the page colour.
                            StyledText {
                                visible: !credit.modelData.icon
                                anchors.centerIn: parent
                                text: credit.modelData.title.charAt(0).toUpperCase()
                                font: Tokens.font.title.large
                                color: SettingsUi.accent
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Tokens.spacing.small

                                StyledText {
                                    Layout.fillWidth: !credit.modelData.base
                                    text: credit.modelData.title
                                    font: Tokens.font.title.small
                                    elide: Text.ElideRight
                                }

                                StyledRect {
                                    visible: !!credit.modelData.base
                                    implicitWidth: baseLabel.implicitWidth + Tokens.padding.medium * 2
                                    implicitHeight: 22
                                    radius: Tokens.rounding.full
                                    color: SettingsUi.accent

                                    StyledText {
                                        id: baseLabel

                                        anchors.centerIn: parent
                                        text: Tr.tr("base")
                                        font: Tokens.font.label.small
                                        color: SettingsUi.onAccent
                                    }
                                }

                                Item {
                                    visible: !!credit.modelData.base
                                    Layout.fillWidth: true
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: credit.modelData.role
                                font: Tokens.font.body.medium
                                color: Colours.palette.m3onSurface
                                wrapMode: Text.WordWrap
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: `${credit.modelData.author}  ·  ${credit.modelData.url.replace("https://", "")}`
                                font: Tokens.font.label.medium
                                color: Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight
                            }
                        }

                        MaterialIcon {
                            Layout.alignment: Qt.AlignTop
                            text: "open_in_new"
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }
                }
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            horizontalAlignment: Text.AlignHCenter
            text: Tr.tr("Free software under the GPL-3.0, like the projects it comes from.")
            font: Tokens.font.label.medium
            color: Colours.palette.m3outline
            wrapMode: Text.WordWrap
        }
    }

    component SectionTitle: RowLayout {
        property alias icon: titleIcon.text
        property alias text: titleText.text

        Layout.fillWidth: true
        Layout.topMargin: Tokens.spacing.medium
        spacing: Tokens.spacing.small

        MaterialIcon {
            id: titleIcon

            color: SettingsUi.accent
        }

        StyledText {
            id: titleText

            font: Tokens.font.title.small
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.spacing.small
            implicitHeight: 1
            color: Qt.alpha(SettingsUi.accent, 0.25)
        }
    }
}
