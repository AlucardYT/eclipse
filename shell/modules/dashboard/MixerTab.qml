pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n
import "media"

Item {
    id: root

    readonly property var apps: {
        const groups = [];
        for (const n of Audio.streams) {
            const cls = n?.properties?.["media.class"] ?? "";
            if (cls ? cls !== "Stream/Output/Audio" : n.isSink)
                continue;
            const name = Audio.getStreamName(n);
            const g = groups.find(x => x.name === name);
            if (g)
                g.nodes.push(n);
            else
                groups.push({
                    name,
                    binary: n.properties["application.process.binary"] || "",
                    nodes: [n]
                });
        }
        return groups;
    }

    implicitWidth: 840
    implicitHeight: Math.max(left.implicitHeight, right.implicitHeight)

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.large

        ColumnLayout {
            id: left

            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            spacing: Tokens.spacing.medium

            Surface {
                Layout.fillWidth: true
                implicitHeight: outCol.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large
                level: Surface.High

                ColumnLayout {
                    id: outCol

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    VolumeRow {
                        icon: Icons.getVolumeIcon(Audio.volume, Audio.muted)
                        label: Audio.sink?.description || Tr.tr("Output")
                        value: Audio.volume
                        muted: Audio.muted
                        strong: true
                        onMoved: v => Audio.setVolume(v)
                        onMuteToggled: if (Audio.sink?.audio)
                            Audio.sink.audio.muted = !Audio.muted
                    }

                    Flow {
                        Layout.fillWidth: true
                        visible: Audio.sinks.length > 1
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: Audio.sinks

                            Chip {
                                required property PwNode modelData

                                text: modelData.description || modelData.name
                                selected: Audio.sink === modelData
                                onClicked: Audio.setAudioSink(modelData)
                            }
                        }
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                implicitHeight: appCol.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large
                level: Surface.High

                ColumnLayout {
                    id: appCol

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    StyledText {
                        text: Tr.tr("Apps")
                        font: Tokens.font.title.small
                    }

                    StyledText {
                        visible: root.apps.length === 0
                        text: Tr.tr("No apps playing audio")
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    ListView {
                        Layout.fillWidth: true
                        implicitHeight: Math.min(contentHeight, 290)
                        visible: count > 0
                        clip: true
                        spacing: Tokens.spacing.medium
                        boundsBehavior: Flickable.StopAtBounds
                        model: ScriptModel {
                            values: root.apps
                            objectProp: "name"
                        }

                        delegate: VolumeRow {
                            required property var modelData

                            width: ListView.view.width
                            appIcon: Icons.getAppIcon(modelData.binary || modelData.name, "audio-x-generic")
                            label: modelData.name
                            value: Math.max(...modelData.nodes.map(n => n?.audio?.volume ?? 0))
                            muted: modelData.nodes.every(n => !!n?.audio?.muted)
                            onMoved: v => modelData.nodes.forEach(n => Audio.setStreamVolume(n, v))
                            onMuteToggled: {
                                const next = !muted;
                                modelData.nodes.forEach(n => Audio.setStreamMuted(n, next));
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            id: right

            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            spacing: Tokens.spacing.medium

            EasyEffectsCard {
                Layout.fillWidth: true
            }

            Surface {
                Layout.fillWidth: true
                visible: EasyEffects.running
                implicitHeight: saveRow.implicitHeight + Tokens.padding.large * 2
                radius: Tokens.rounding.large
                level: Surface.High

                RowLayout {
                    id: saveRow

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.medium

                    StyledTextField {
                        id: presetName

                        Layout.fillWidth: true
                        placeholderText: Tr.tr("Save equalizer as…")
                        onAccepted: save.clicked()
                    }

                    TextButton {
                        id: save

                        text: Tr.tr("Save")
                        type: TextButton.Tonal
                        enabled: presetName.text.trim() !== ""
                        onClicked: if (EasyEffects.savePreset(presetName.text))
                            presetName.text = ""
                    }

                    IconButton {
                        visible: EasyEffects.activePreset !== "" && EasyEffects.activePreset !== EasyEffects.eqPreset && EasyEffects.presets.includes(EasyEffects.activePreset)
                        icon: "delete"
                        type: IconButton.Text
                        onClicked: EasyEffects.removePreset(EasyEffects.activePreset)
                    }
                }
            }
        }
    }

    component Chip: StyledRect {
        id: chip

        property string text
        property bool selected

        signal clicked

        implicitWidth: Math.min(chipText.implicitWidth, 220) + Tokens.padding.large * 2
        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: selected ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.7)

        StateLayer {
            radius: Tokens.rounding.full
            color: Colours.palette.m3onSurface
            onClicked: chip.clicked()
        }

        StyledText {
            id: chipText

            anchors.centerIn: parent
            width: Math.min(implicitWidth, 220)
            text: chip.text
            elide: Text.ElideRight
            font: Tokens.font.label.large
            color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
        }
    }

    component VolumeRow: RowLayout {
        id: row

        property string icon
        property string appIcon
        property string label
        property real value
        property bool muted
        property bool strong

        signal moved(real v)
        signal muteToggled

        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        Item {
            implicitWidth: 36
            implicitHeight: 36

            IconButton {
                anchors.centerIn: parent
                visible: !row.appIcon
                icon: row.icon
                type: row.strong ? IconButton.Tonal : IconButton.Text
                onClicked: row.muteToggled()
            }

            Image {
                anchors.fill: parent
                visible: !!row.appIcon
                source: row.appIcon
                sourceSize: Qt.size(72, 72)
                opacity: row.muted ? 0.4 : 1

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.muteToggled()
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall

            RowLayout {
                Layout.fillWidth: true

                StyledText {
                    Layout.fillWidth: true
                    text: row.label
                    elide: Text.ElideRight
                    font: row.strong ? Tokens.font.title.small : Tokens.font.body.medium
                }

                StyledText {
                    text: row.muted ? Tr.tr("Muted") : `${Math.round(row.value * 100)}%`
                    font: Tokens.font.label.medium
                    color: Colours.palette.m3onSurfaceVariant
                }
            }

            StyledSlider {
                Layout.fillWidth: true
                implicitHeight: row.strong ? 28 : 22
                enabled: !row.muted
                value: row.value
                onInteraction: v => row.moved(v)
            }
        }
    }
}
