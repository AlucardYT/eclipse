import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.modules.launcher.services
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Cores")
    isSubPage: true

    readonly property list<var> variantData: [
        { name: "vibrant", label: Tr.tr("Vibrante") },
        { name: "tonalspot", label: Tr.tr("Tonal Spot") },
        { name: "expressive", label: Tr.tr("Expressivo") },
        { name: "fidelity", label: Tr.tr("Fidelidade") },
        { name: "content", label: Tr.tr("Conteúdo") },
        { name: "fruitsalad", label: Tr.tr("Salada de frutas") },
        { name: "rainbow", label: Tr.tr("Arco-íris") },
        { name: "neutral", label: Tr.tr("Neutro") },
        { name: "monochrome", label: Tr.tr("Monocromático") }
    ]

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Variants {
            id: schemeItems
            model: Schemes.list
            MenuItem {
                required property var modelData
                text: `${modelData.name} ${modelData.flavour}`
                onClicked: {
                    Quickshell.execDetached(["caelestia", "scheme", "set", "-n", modelData.name, "-f", modelData.flavour]);
                }
            }
        }

        Variants {
            id: variantItems
            model: root.variantData
            MenuItem {
                required property var modelData
                text: modelData.label
                onClicked: {
                    Quickshell.execDetached(["caelestia", "scheme", "set", "-v", modelData.name]);
                }
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Esquema de cores inteligente")
            subtext: Tr.tr("Definir o modo e a variante do tema a partir do wallpaper")
            checked: GlobalConfig.services.smartScheme
            onToggled: GlobalConfig.services.smartScheme = checked
        }

        SectionHeader {
            text: Tr.tr("Configurações do esquema")
        }

        SelectRow {
            first: true
            label: Tr.tr("Esquema de cores")
            subtext: Tr.tr("Selecione o estilo base do esquema de cores")
            menuItems: schemeItems.instances
            active: {
                const current = Colours.scheme + " " + Colours.flavour;
                const list = menuItems;
                for (let i = 0; i < list.length; i++) {
                    if (list[i].text === current)
                        return list[i];
                }
                return null;
            }
            fallbackText: Colours.scheme + " " + Colours.flavour
        }

        SelectRow {
            last: true
            label: Tr.tr("Variante do esquema")
            subtext: Tr.tr("Selecione o algoritmo de distribuição de cores")
            menuItems: variantItems.instances
            active: {
                const current = Colours.variant;
                let match = null;
                for (let i = 0; i < root.variantData.length; i++) {
                    if (root.variantData[i].name === current) {
                        match = root.variantData[i];
                        break;
                    }
                }
                if (!match) return null;
                const list = menuItems;
                for (let i = 0; i < list.length; i++) {
                    if (list[i].text === match.label)
                        return list[i];
                }
                return null;
            }
            fallbackText: Colours.variant
        }
    }
}
