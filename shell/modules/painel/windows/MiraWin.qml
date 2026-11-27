pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.painel
import qs.i18n

// Mira: liga/desliga e ajusta a mira desenhada no meio da tela (camada que deixa o clique passar)
ColumnLayout {
    id: root

    readonly property var m: PainelConfig.mira ?? {}
    readonly property var styles: [
        { id: "cruz", label: Tr.tr("Cruz") },
        { id: "cruzponto", label: Tr.tr("Cruz + ponto") },
        { id: "ponto", label: Tr.tr("Ponto") },
        { id: "circulo", label: Tr.tr("Círculo") },
        { id: "t", label: "T" }
    ]
    readonly property var colors: ["#00ff66", "#ffffff", "#ff3355", "#00e5ff", "#ffe14d", "#ff66ff"]

    spacing: Tokens.spacing.medium

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        // prévia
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
                    checked: PainelConfig.button("mira")
                    onToggled: PainelConfig.setButton("mira", checked)
                }

                StyledText {
                    text: Tr.tr("Mira na tela")
                    font: Tokens.font.body.medium
                }
            }
        }
    }

    // estilos, cores e tamanhos (setinha da janela)
    Expander {
        expanded: Painel.open && !!PainelConfig.win("mira").expanded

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
                    onClicked: PainelConfig.setMira({ style: modelData.id })
                }
            }
        }

        // cores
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
                        onClicked: PainelConfig.setMira({ color: sw.modelData })
                    }
                }
            }

            StyledSwitch {
                Layout.leftMargin: Tokens.spacing.medium
                checked: root.m.outline !== false
                onToggled: PainelConfig.setMira({ outline: checked })
            }

            StyledText {
                text: Tr.tr("Contorno")
                font: Tokens.font.label.large
            }
        }

        MiraSlider {
            label: Tr.tr("Tamanho")
            key: "size"
            from: 6
            to: 60
        }

        MiraSlider {
            label: Tr.tr("Espessura")
            key: "thickness"
            from: 1
            to: 8
        }

        MiraSlider {
            label: Tr.tr("Vão no meio")
            key: "gap"
            from: 0
            to: 20
        }
    }

    Item {
        implicitHeight: 1
    }

    component MiraSlider: RowLayout {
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
            // o StyledSlider avisa por interaction(posição 0–1), não por moved
            onInteraction: v => PainelConfig.setMira({ [ms.key]: Math.round(ms.from + v * (ms.to - ms.from)) })
        }

        StyledText {
            Layout.preferredWidth: 26
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.m[ms.key] ?? 0)
            font: Tokens.font.mono.small
        }
    }
}
