pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Áreas de trabalho")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        StepperRow {
            first: true
            label: Tr.tr("Visível")
            subtext: Tr.tr("Número de áreas de trabalho exibidas")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "shown"
            value: root.targetConfig.bar.workspaces.shown
            from: 1
            to: 20
            stepSize: 1
            onMoved: v => {
                root.targetConfig.bar.workspaces.shown = v;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Indicador de ativo")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "activeIndicator"
            checked: root.targetConfig.bar.workspaces.activeIndicator
            onToggled: {
                root.targetConfig.bar.workspaces.activeIndicator = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Rastro ativo")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "activeTrail"
            checked: root.targetConfig.bar.workspaces.activeTrail
            onToggled: {
                root.targetConfig.bar.workspaces.activeTrail = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Fundo das ocupadas")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "occupiedBg"
            checked: root.targetConfig.bar.workspaces.occupiedBg
            onToggled: {
                root.targetConfig.bar.workspaces.occupiedBg = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Usar ícones Material nos indicadores")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "useIcon"
            checked: root.targetConfig.bar.workspaces.useIcon
            onToggled: {
                root.targetConfig.bar.workspaces.useIcon = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mostrar janelas")
            subtext: Tr.tr("Mostrar os ícones das janelas abertas em cada área de trabalho")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "showWindows"
            checked: root.targetConfig.bar.workspaces.showWindows
            onToggled: {
                root.targetConfig.bar.workspaces.showWindows = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mostrar vazias")
            subtext: Tr.tr("Mostrar áreas de trabalho inativas e vazias")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "showUnoccupied"
            checked: root.targetConfig.bar.workspaces.showUnoccupied
            onToggled: {
                root.targetConfig.bar.workspaces.showUnoccupied = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Janelas em áreas de trabalho especiais")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "showWindowsOnSpecialWorkspaces"
            checked: root.targetConfig.bar.workspaces.showWindowsOnSpecialWorkspaces
            onToggled: {
                root.targetConfig.bar.workspaces.showWindowsOnSpecialWorkspaces = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Máximo de ícones de janela")
            subtext: Tr.tr("Máximo de ícones de janela por área de trabalho")
            configNode: root.targetConfig.bar.workspaces
            propertyName: "maxWindowIcons"
            value: root.targetConfig.bar.workspaces.maxWindowIcons
            from: 0
            to: 20
            stepSize: 1
            onMoved: v => {
                root.targetConfig.bar.workspaces.maxWindowIcons = v;
                root.targetConfig.save();
            }
        }
    }
}
