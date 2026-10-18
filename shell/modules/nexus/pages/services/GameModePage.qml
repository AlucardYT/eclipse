import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.components.images
import qs.utils
import qs.services
import qs.modules.nexus.common
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Caelestia
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Modo jogo")
    isSubPage: true

    ColumnLayout {
        id: layout
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Regras de ativação automática")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Ativar automaticamente")
            subtext: Tr.tr("Ligar o modo jogo quando uma janela alvo estiver em foco ou aberta")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "autoEnable"
            checked: root.targetConfig.utilities.gameMode.autoEnable
            onToggled: {
                root.targetConfig.utilities.gameMode.autoEnable = checked;
                root.targetConfig.save();
            }
        }

        NavRow {
            last: true
            icon: "ads_click"
            text: Tr.tr("Janelas alvo")
            subtext: Tr.tr("Adicionar ou remover alvos de ativação automática")
            onClicked: root.nState.openSubPage(3)
        }

        SectionHeader {
            text: Tr.tr("Ajustes do Hyprland")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Desativar animações")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandAnimations"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandAnimations
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandAnimations = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar desfoque")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandBlur"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandBlur
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandBlur = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar espaçamentos e arredondamento")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandGaps"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandGaps
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandGaps = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar sombras")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandShadows"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandShadows
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandShadows = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar transparência das janelas")
            last: true
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableWindowTransparency"
            checked: root.targetConfig.utilities.gameMode.disableWindowTransparency
            onToggled: {
                root.targetConfig.utilities.gameMode.disableWindowTransparency = checked;
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Ajustes de recursos do MiDnight")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Desativar transparência do shell")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableShellTransparency"
            checked: root.targetConfig.utilities.gameMode.disableShellTransparency
            onToggled: {
                root.targetConfig.utilities.gameMode.disableShellTransparency = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar transparência dos avisos")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableToastTransparency"
            checked: root.targetConfig.utilities.gameMode.disableToastTransparency
            onToggled: {
                root.targetConfig.utilities.gameMode.disableToastTransparency = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar letras na área de trabalho")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableDesktopLyrics"
            checked: root.targetConfig.utilities.gameMode.disableDesktopLyrics
            onToggled: {
                root.targetConfig.utilities.gameMode.disableDesktopLyrics = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: Tr.tr("Desativar visualizador")
            last: true
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableVisualizer"
            checked: root.targetConfig.utilities.gameMode.disableVisualizer
            onToggled: {
                root.targetConfig.utilities.gameMode.disableVisualizer = checked;
                root.targetConfig.save();
            }
        }
    }
}
