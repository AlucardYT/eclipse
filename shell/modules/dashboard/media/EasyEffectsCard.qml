pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// EasyEffects no player: liga/desliga, presets de saída e equalizador rápido.
StyledRect {
    id: root

    implicitHeight: col.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.large
    color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.55)

    onVisibleChanged: if (visible)
        EasyEffects.refresh()
    Component.onCompleted: EasyEffects.refresh()

    ColumnLayout {
        id: col

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            StyledRect {
                implicitWidth: 36
                implicitHeight: 36
                radius: Tokens.rounding.full
                color: EasyEffects.running && !EasyEffects.bypass ? Colours.palette.m3primary : Colours.palette.m3surfaceContainerHighest

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "graphic_eq"
                    color: EasyEffects.running && !EasyEffects.bypass ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    text: "EasyEffects"
                    font: Tokens.font.title.small
                }

                StyledText {
                    Layout.fillWidth: true
                    text: !EasyEffects.running ? Tr.tr("Desligado") : EasyEffects.bypass ? Tr.tr("Efeitos desativados") : (EasyEffects.activePreset || Tr.tr("Sem preset"))
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }

            IconButton {
                type: IconButton.Text
                icon: "open_in_new"
                onClicked: EasyEffects.openApp()
            }

            StyledSwitch {
                visible: EasyEffects.running
                checked: !EasyEffects.bypass
                onToggled: EasyEffects.setBypass(!checked)
            }

            TextButton {
                visible: !EasyEffects.running
                text: Tr.tr("Iniciar")
                onClicked: EasyEffects.start()
            }
        }

        // presets
        Flow {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small
            visible: EasyEffects.running && EasyEffects.presets.length > 0

            Repeater {
                model: EasyEffects.presets

                delegate: StyledRect {
                    id: chip

                    required property string modelData
                    readonly property bool current: EasyEffects.activePreset === modelData

                    implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                    implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.full
                    color: current ? Colours.palette.m3secondaryContainer : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.7)

                    StateLayer {
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3onSurface
                        onClicked: EasyEffects.loadPreset(chip.modelData)
                    }

                    StyledText {
                        id: chipText

                        anchors.centerIn: parent
                        text: chip.modelData === EasyEffects.eqPreset ? Tr.tr("Equalizador") : chip.modelData
                        font: Tokens.font.label.large
                        color: chip.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    }
                }
            }
        }

        // equalizador rápido
        Repeater {
            model: [
                {
                    band: "bass",
                    label: Tr.tr("Graves"),
                    icon: "speaker"
                },
                {
                    band: "mid",
                    label: Tr.tr("Médios"),
                    icon: "mic"
                },
                {
                    band: "treble",
                    label: Tr.tr("Agudos"),
                    icon: "music_note"
                }
            ]

            delegate: RowLayout {
                id: eqRow

                required property var modelData
                readonly property real gain: EasyEffects[modelData.band]

                Layout.fillWidth: true
                visible: EasyEffects.running
                spacing: Tokens.spacing.medium

                StyledText {
                    Layout.preferredWidth: 56
                    text: eqRow.modelData.label
                    font: Tokens.font.label.large
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledSlider {
                    Layout.fillWidth: true
                    implicitHeight: 24
                    from: -12
                    to: 12
                    stepSize: 0.5
                    value: eqRow.gain
                    onInteraction: v => { // v = posição 0–1
                        EasyEffects.setEq(eqRow.modelData.band, from + v * (to - from));
                        if (EasyEffects.activePreset !== EasyEffects.eqPreset)
                            EasyEffects.activePreset = EasyEffects.eqPreset;
                    }
                }

                StyledText {
                    Layout.preferredWidth: 48
                    horizontalAlignment: Text.AlignRight
                    text: (eqRow.gain > 0 ? "+" : "") + eqRow.gain.toFixed(1) + " dB"
                    font: Tokens.font.label.medium
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }

        TextButton {
            Layout.alignment: Qt.AlignRight
            visible: EasyEffects.running && (EasyEffects.bass !== 0 || EasyEffects.mid !== 0 || EasyEffects.treble !== 0)
            text: Tr.tr("Zerar equalizador")
            onClicked: EasyEffects.resetEq()
        }
    }
}
