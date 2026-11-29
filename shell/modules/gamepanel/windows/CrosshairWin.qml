pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.gamepanel
import qs.i18n

ColumnLayout {
    id: root

    readonly property var m: GamePanelConfig.crosshair ?? {}
    readonly property var styles: [
        { id: "cruz", label: Tr.tr("Cross") },
        { id: "cruzponto", label: Tr.tr("Cross + dot") },
        { id: "ponto", label: Tr.tr("Dot") },
        { id: "circulo", label: Tr.tr("Circle") },
        { id: "t", label: "T" }
    ]
    readonly property var colors: ["#00ff66", "#ffffff", "#ff3355", "#00e5ff", "#ffe14d", "#ff66ff"]

    spacing: Tokens.spacing.medium

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        StyledRect {
            implicitWidth: 96
            implicitHeight: 96
            radius: Tokens.rounding.medium
            color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

            CrosshairShape {
                anchors.centerIn: parent
                cfg: root.m
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            RowLayout {
                spacing: Tokens.spacing.small

                StyledSwitch {
                    checked: GamePanelConfig.button("mira")
                    onToggled: GamePanelConfig.setButton("mira", checked)
                }

                StyledText {
                    text: Tr.tr("Crosshair on screen")
                    font: Tokens.font.body.medium
                }
            }
        }
    }

    Expander {
        expanded: GamePanel.open && !!GamePanelConfig.win("mira").expanded

        Flow {
            Layout.fillWidth: true
            Layout.preferredWidth: 340
            spacing: Tokens.spacing.extraSmall

            Repeater {
                model: root.styles

                delegate: IconTextButton {
                    required property var modelData

                    text: modelData.label
                    icon: ""
                    type: IconTextButton.Tonal
                    isToggle: true
                    checked: root.m.style === modelData.id
                    onClicked: GamePanelConfig.setMira({ style: modelData.id })
                }
            }
        }

        RowLayout {
            spacing: Tokens.spacing.small

            Repeater {
                model: root.colors

                delegate: StyledRect {
                    id: sw

                    required property string modelData

                    implicitWidth: 28
                    implicitHeight: 28
                    radius: Tokens.rounding.full
                    color: modelData
                    border.width: root.m.color === modelData ? 3 : 1
                    border.color: root.m.color === modelData ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                    StateLayer {
                        radius: sw.radius
                        color: Colours.on(sw.modelData)
                        onClicked: GamePanelConfig.setMira({ color: sw.modelData })
                    }
                }
            }

            StyledSwitch {
                Layout.leftMargin: Tokens.spacing.medium
                checked: root.m.outline !== false
                onToggled: GamePanelConfig.setMira({ outline: checked })
            }

            StyledText {
                text: Tr.tr("Outline")
                font: Tokens.font.label.large
            }
        }

        CrosshairSlider {
            label: Tr.tr("Size")
            key: "size"
            from: 6
            to: 60
        }

        CrosshairSlider {
            label: Tr.tr("Thickness")
            key: "thickness"
            from: 1
            to: 8
        }

        CrosshairSlider {
            label: Tr.tr("Center gap")
            key: "gap"
            from: 0
            to: 20
        }
    }

    Item {
        implicitHeight: 1
    }

    component CrosshairSlider: RowLayout {
        id: ms

        property string label
        property string key
        property real from
        property real to

        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        StyledText {
            Layout.preferredWidth: 90
            text: ms.label
            font: Tokens.font.label.large
        }

        StyledSlider {
            Layout.fillWidth: true
            from: ms.from
            to: ms.to
            stepSize: 1
            value: root.m[ms.key] ?? ms.from
            onInteraction: v => GamePanelConfig.setMira({ [ms.key]: Math.round(ms.from + v * (ms.to - ms.from)) })
        }

        StyledText {
            Layout.preferredWidth: 26
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.m[ms.key] ?? 0)
            font: Tokens.font.mono.small
        }
    }
}
