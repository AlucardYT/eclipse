pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Wallpaper no ritmo da música (services/WallBeat.qml). Opções em ShellExtras (extras.json).
PageBase {
    id: root

    title: Tr.tr("Wallpaper to the beat")
    isSubPage: true

    // Apps tocando som agora (agrupados como no OSD) + os já escolhidos que estão fechados
    readonly property var appList: {
        const list = [];
        const seen = {};
        for (const node of Audio.streams) {
            const props = node?.properties ?? {};
            if (!node?.audio || props["media.class"] !== "Stream/Output/Audio")
                continue;
            const name = props["application.name"] || node.name || "";
            if (!name || name === "quickshell" || seen[name])
                continue;
            seen[name] = true;
            list.push({
                name: name,
                binary: props["application.process.binary"] || "",
                iconName: props["application.icon-name"] || "",
                playing: true
            });
        }
        for (const name of ShellExtras.wallBeatApps ?? []) {
            if (!seen[name]) {
                seen[name] = true;
                list.push({ name: name, binary: "", iconName: "", playing: false });
            }
        }
        return list;
    }

    function toggleApp(name: string, on: bool): void {
        const apps = (ShellExtras.wallBeatApps ?? []).filter(a => a !== name);
        if (on)
            apps.push(name);
        ShellExtras.wallBeatApps = apps;
    }

    // Chips de opção (mesmo visual do End4ClockPage)
    component ChipRow: ConnectedRect {
        id: chipRow

        required property list<string> values
        required property list<string> labels
        required property string current
        property string label
        signal picked(value: string)

        Layout.fillWidth: true
        implicitHeight: chipColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: chipColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: chipRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: chipRow.labels

                    delegate: StyledRect {
                        id: chip

                        required property string modelData
                        required property int index
                        readonly property bool selected: chipRow.values[index] === chipRow.current

                        implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: chip.radius
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: chipRow.picked(chipRow.values[chip.index])
                        }

                        StyledText {
                            id: chipText

                            anchors.centerIn: parent
                            text: chip.modelData
                            font: Tokens.font.body.small
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: column

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Wallpaper to the music beat")
            subtext: Tr.tr("Images and videos pulse and sway with the bass. Wallpaper Engine scenes don't move")
            checked: ShellExtras.wallBeat
            onToggled: ShellExtras.wallBeat = checked
        }

        ChipRow {
            enabled: ShellExtras.wallBeat
            label: Tr.tr("Effect")
            values: ["pulsar", "balancar", "ambos"]
            labels: [Tr.tr("Pulse"), Tr.tr("Sway"), Tr.tr("Pulse and sway")]
            current: ShellExtras.wallBeatMode
            onPicked: v => ShellExtras.wallBeatMode = v
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: ShellExtras.wallBeat
            label: Tr.tr("Intensity")
            // 0..1 no slider = 0.2..2.0
            value: (ShellExtras.wallBeatIntensity - 0.2) / 1.8
            valueLabel: Math.round(ShellExtras.wallBeatIntensity * 100) + "%"
            onMoved: v => ShellExtras.wallBeatIntensity = Math.round((0.2 + v * 1.8) * 20) / 20
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            enabled: ShellExtras.wallBeat && !(ShellExtras.wallBeatApps ?? []).length
            text: Tr.tr("Only while music plays")
            subtext: Tr.tr("Stays still when no player is playing (applies to \"All apps\")")
            checked: ShellExtras.wallBeatOnlyPlaying
            onToggled: ShellExtras.wallBeatOnlyPlaying = checked
        }

        SectionHeader {
            text: Tr.tr("Applications")
        }

        ToggleRow {
            first: true
            last: root.appList.length === 0
            Layout.fillWidth: true
            enabled: ShellExtras.wallBeat
            text: Tr.tr("All apps")
            subtext: Tr.tr("Reacts to all PC sound. Turn on an app below to follow only it")
            checked: !(ShellExtras.wallBeatApps ?? []).length
            onToggled: {
                if (checked)
                    ShellExtras.wallBeatApps = [];
                else
                    checked = true; // escolher um app abaixo é o que desliga
            }
        }

        Repeater {
            model: root.appList

            delegate: ConnectedRect {
                id: appRow

                required property var modelData
                required property int index
                readonly property DesktopEntry entry: DesktopEntries.heuristicLookup(modelData.binary || modelData.name)
                readonly property bool selected: (ShellExtras.wallBeatApps ?? []).includes(modelData.name)

                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.extraSmall / 2 - column.spacing
                last: index === root.appList.length - 1
                enabled: ShellExtras.wallBeat
                opacity: enabled ? 1 : 0.5
                implicitHeight: appLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: appLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.largeIncreased
                    spacing: Tokens.spacing.medium

                    IconImage {
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                        source: Quickshell.iconPath(appRow.entry?.icon || appRow.modelData.iconName || appRow.modelData.name.toLowerCase(), "audio-volume-high")
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: appRow.entry?.name || appRow.modelData.name
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: appRow.modelData.playing ? Tr.tr("Playing sound now") : Tr.tr("Closed")
                            font: Tokens.font.label.small
                            color: Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideRight
                        }
                    }

                    StyledSwitch {
                        checked: appRow.selected
                        onToggled: root.toggleApp(appRow.modelData.name, checked)
                    }
                }
            }
        }
    }
}
