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

PageBase {
    id: root

    title: qsTr("Modo jogo")
    isSubPage: true

    ColumnLayout {
        id: layout
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Regras de ativação automática")
        }

        ToggleRow {
            first: true
            text: qsTr("Ativar automaticamente")
            subtext: qsTr("Ligar o modo jogo quando uma janela alvo estiver em foco ou aberta")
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
            text: qsTr("Janelas alvo")
            subtext: qsTr("Adicionar ou remover alvos de ativação automática")
            onClicked: root.nState.openSubPage(3)
        }

        SectionHeader {
            text: qsTr("Ajustes do Hyprland")
        }

        ToggleRow {
            first: true
            text: qsTr("Desativar animações")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandAnimations"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandAnimations
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandAnimations = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar desfoque")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandBlur"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandBlur
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandBlur = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar espaçamentos e arredondamento")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandGaps"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandGaps
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandGaps = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar sombras")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableHyprlandShadows"
            checked: root.targetConfig.utilities.gameMode.disableHyprlandShadows
            onToggled: {
                root.targetConfig.utilities.gameMode.disableHyprlandShadows = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar transparência das janelas")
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
            text: qsTr("Ajustes de recursos do MiDnight")
        }

        ToggleRow {
            first: true
            text: qsTr("Desativar transparência do shell")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableShellTransparency"
            checked: root.targetConfig.utilities.gameMode.disableShellTransparency
            onToggled: {
                root.targetConfig.utilities.gameMode.disableShellTransparency = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar transparência dos avisos")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableToastTransparency"
            checked: root.targetConfig.utilities.gameMode.disableToastTransparency
            onToggled: {
                root.targetConfig.utilities.gameMode.disableToastTransparency = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar letras na área de trabalho")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableDesktopLyrics"
            checked: root.targetConfig.utilities.gameMode.disableDesktopLyrics
            onToggled: {
                root.targetConfig.utilities.gameMode.disableDesktopLyrics = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar visualizador")
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableVisualizer"
            checked: root.targetConfig.utilities.gameMode.disableVisualizer
            onToggled: {
                root.targetConfig.utilities.gameMode.disableVisualizer = checked;
                root.targetConfig.save();
            }
        }
        ToggleRow {
            text: qsTr("Desativar os shimejis")
            last: true
            configNode: root.targetConfig.utilities.gameMode
            propertyName: "disableShimeji"
            checked: root.targetConfig.utilities.gameMode.disableShimeji
            onToggled: {
                root.targetConfig.utilities.gameMode.disableShimeji = checked;
                root.targetConfig.save();
            }
        }
    }
}
