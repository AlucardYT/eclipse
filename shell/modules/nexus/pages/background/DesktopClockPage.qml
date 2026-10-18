import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components.controls
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root
    title: Tr.tr("Relógio na área de trabalho")
    isSubPage: true

    readonly property list<string> positionValues: ["top-left", "top-center", "top-right", "middle-left", "middle-center", "middle-right", "bottom-left", "bottom-center", "bottom-right"]
    readonly property list<MenuItem> positionItems: [
        MenuItem { text: Tr.tr("Em cima à esquerda") },
        MenuItem { text: Tr.tr("Em cima no centro") },
        MenuItem { text: Tr.tr("Em cima à direita") },
        MenuItem { text: Tr.tr("Meio à esquerda") },
        MenuItem { text: Tr.tr("Meio no centro") },
        MenuItem { text: Tr.tr("Meio à direita") },
        MenuItem { text: Tr.tr("Embaixo à esquerda") },
        MenuItem { text: Tr.tr("Embaixo no centro") },
        MenuItem { text: Tr.tr("Embaixo à direita") }
    ]

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Ativar relógio na área de trabalho")
            configNode: root.targetConfig.background.desktopClock
            propertyName: "enabled"
            checked: root.targetConfig.background.desktopClock.enabled
            onToggled: {
                root.targetConfig.background.desktopClock.enabled = checked;
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Aparência")
        }

        SelectRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Posição")
            configNode: root.targetConfig.background.desktopClock
            propertyName: "position"
            menuItems: root.positionItems
            active: root.positionItems[root.positionValues.indexOf(root.targetConfig.background.desktopClock.position)] ?? root.positionItems[4]
            onSelected: item => {
                let idx = root.positionItems.indexOf(item);
                if (idx !== -1) {
                    root.targetConfig.background.desktopClock.position = root.positionValues[idx];
                    root.targetConfig.save();
                }
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Escala")
            configNode: root.targetConfig.background.desktopClock
            propertyName: "scale"
            value: (root.targetConfig.background.desktopClock.scale - 0.5) / 2.5
            valueLabel: (0.5 + value * 2.5).toFixed(1) + "x"
            onMoved: v => {
                root.targetConfig.background.desktopClock.scale = 0.5 + v * 2.5;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Inverter cores")
            subtext: Tr.tr("Inverter a cor do relógio com wallpaper claro")
            configNode: root.targetConfig.background.desktopClock
            propertyName: "invertColors"
            checked: root.targetConfig.background.desktopClock.invertColors
            onToggled: {
                root.targetConfig.background.desktopClock.invertColors = checked;
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Plano de fundo")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Ativar fundo")
            configNode: root.targetConfig.background.desktopClock.background
            propertyName: "enabled"
            checked: root.targetConfig.background.desktopClock.background.enabled
            onToggled: {
                root.targetConfig.background.desktopClock.background.enabled = checked;
                root.targetConfig.save();
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Opacidade")
            configNode: root.targetConfig.background.desktopClock.background
            propertyName: "opacity"
            value: root.targetConfig.background.desktopClock.background.opacity
            valueLabel: Math.round(value * 100) + "%"
            onMoved: v => {
                root.targetConfig.background.desktopClock.background.opacity = v;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.desktopClock.background.enabled
        }

        ToggleRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Desfoque")
            configNode: root.targetConfig.background.desktopClock.background
            propertyName: "blur"
            checked: root.targetConfig.background.desktopClock.background.blur
            onToggled: {
                root.targetConfig.background.desktopClock.background.blur = checked;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.desktopClock.background.enabled
        }

        SectionHeader {
            text: Tr.tr("Sombra")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Ativar sombra")
            configNode: root.targetConfig.background.desktopClock.shadow
            propertyName: "enabled"
            checked: root.targetConfig.background.desktopClock.shadow.enabled
            onToggled: {
                root.targetConfig.background.desktopClock.shadow.enabled = checked;
                root.targetConfig.save();
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            Layout.fillWidth: true
            label: Tr.tr("Opacidade")
            configNode: root.targetConfig.background.desktopClock.shadow
            propertyName: "opacity"
            value: root.targetConfig.background.desktopClock.shadow.opacity
            valueLabel: Math.round(value * 100) + "%"
            onMoved: v => {
                root.targetConfig.background.desktopClock.shadow.opacity = v;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.desktopClock.shadow.enabled
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Intensidade do desfoque")
            configNode: root.targetConfig.background.desktopClock.shadow
            propertyName: "blur"
            value: root.targetConfig.background.desktopClock.shadow.blur / 2.0
            valueLabel: (value * 2.0).toFixed(1)
            onMoved: v => {
                root.targetConfig.background.desktopClock.shadow.blur = v * 2.0;
                root.targetConfig.save();
            }
            enabled: root.targetConfig.background.desktopClock.shadow.enabled
        }
    }
}
