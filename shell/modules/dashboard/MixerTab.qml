pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import "mixer"

Item {
    id: root

    property bool saving

    readonly property bool on: EasyEffects.running && !EasyEffects.bypass
    readonly property string curve: EasyEffects.curves.find(c => JSON.stringify(c.gains) === JSON.stringify(EasyEffects.gains))?.id ?? ""

    function freq(f: int): string {
        return f >= 1000 ? `${f / 1000}k` : `${f}`;
    }

    function db(v: real): string {
        return `${v > 0 ? "+" : ""}${v.toFixed(1)}`;
    }

    function useEq(): void {
        if (EasyEffects.activePreset !== EasyEffects.eqPreset)
            EasyEffects.activePreset = EasyEffects.eqPreset;
    }

    implicitWidth: 840
    implicitHeight: 400

    Component.onCompleted: EasyEffects.refresh()

    Surface {
        anchors.fill: parent
        radius: Tokens.rounding.large
        level: Surface.High

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                ColumnLayout {
                    spacing: 0

                    StyledText {
                        text: Tr.tr("Equalizer")
                        font: Tokens.font.title.small
                    }

                    StyledText {
                        text: !EasyEffects.running ? Tr.tr("Easy Effects is off") : EasyEffects.bypass ? Tr.tr("Effects bypassed") : (EasyEffects.activePreset === EasyEffects.eqPreset ? Tr.tr("Custom") : EasyEffects.activePreset || Tr.tr("No preset"))
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                IconButton {
                    icon: "open_in_new"
                    type: IconButton.Text
                    onClicked: EasyEffects.openApp()
                }

                IconButton {
                    icon: "power_settings_new"
                    type: IconButton.Filled
                    isToggle: true
                    checked: root.on
                    onClicked: {
                        if (!EasyEffects.running)
                            EasyEffects.start();
                        else
                            EasyEffects.setBypass(!EasyEffects.bypass);
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Tokens.spacing.medium

                Repeater {
                    model: EasyEffects.freqs.length

                    Strip {
                        required property int index
                        readonly property real gain: EasyEffects.gains[index] ?? 0

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        from: -12
                        to: 12
                        step: 0.5
                        bipolar: true
                        readonly property bool bandOn: EasyEffects.bands[index] !== false

                        label: root.freq(EasyEffects.freqs[index])
                        readout: bandOn ? root.db(gain) : "—"
                        value: gain
                        active: root.on && bandOn
                        toggleIcon: "power_settings_new"
                        checked: bandOn
                        onMoved: v => {
                            EasyEffects.setGain(index, v);
                            root.useEq();
                        }
                        onToggled: {
                            EasyEffects.toggleBand(index);
                            root.useEq();
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Flow {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small
                    visible: !root.saving

                    Repeater {
                        model: EasyEffects.curves

                        Chip {
                            required property var modelData

                            text: Tr.tr(modelData.label)
                            selected: root.curve === modelData.id && EasyEffects.activePreset === EasyEffects.eqPreset
                            onClicked: {
                                EasyEffects.setGains(modelData.gains);
                                root.useEq();
                            }
                        }
                    }

                    Repeater {
                        model: EasyEffects.presets.filter(p => p !== EasyEffects.eqPreset)

                        Chip {
                            required property string modelData

                            icon: "bookmark"
                            text: modelData
                            selected: EasyEffects.activePreset === modelData
                            onClicked: EasyEffects.loadPreset(modelData)
                        }
                    }
                }

                StyledTextField {
                    id: presetName

                    Layout.fillWidth: true
                    visible: root.saving
                    placeholderText: Tr.tr("Preset name")
                    onAccepted: saveBtn.clicked()
                }

                IconButton {
                    id: saveBtn

                    visible: root.saving
                    icon: "check"
                    type: IconButton.Filled
                    disabled: presetName.text.trim() === ""
                    onClicked: if (EasyEffects.savePreset(presetName.text)) {
                        presetName.text = "";
                        root.saving = false;
                    }
                }

                IconButton {
                    visible: !root.saving && EasyEffects.activePreset !== "" && EasyEffects.activePreset !== EasyEffects.eqPreset && EasyEffects.presets.includes(EasyEffects.activePreset)
                    icon: "delete"
                    type: IconButton.Text
                    onClicked: EasyEffects.removePreset(EasyEffects.activePreset)
                }

                Chip {
                    visible: EasyEffects.running
                    icon: root.saving ? "close" : "add"
                    text: root.saving ? Tr.tr("Cancel") : Tr.tr("Save preset")
                    onClicked: {
                        root.saving = !root.saving;
                        if (root.saving)
                            presetName.forceActiveFocus();
                    }
                }
            }
        }
    }

    component Chip: StyledRect {
        id: chip

        property string text
        property string icon
        property bool selected

        signal clicked

        implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 30
        radius: Tokens.rounding.full
        color: selected ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.7)

        StateLayer {
            radius: Tokens.rounding.full
            color: Colours.palette.m3onSurface
            onClicked: chip.clicked()
        }

        RowLayout {
            id: chipRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                visible: !!chip.icon
                text: chip.icon
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                Layout.maximumWidth: 200
                text: chip.text
                elide: Text.ElideRight
                font: Tokens.font.label.large
                color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
            }
        }
    }
}
