pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Launcher")
    isSubPage: true

    // Move a aba "id" uma posição (dir = -1 sobe, 1 desce) e salva a ordem inteira
    function moveTab(id: string, dir: int): void {
        const ids = Apps.orderedTabDefs.map(d => d.id);
        const i = ids.indexOf(id);
        const j = i + dir;
        if (i < 0 || j < 0 || j >= ids.length)
            return;
        [ids[i], ids[j]] = [ids[j], ids[i]];
        ShellExtras.launcherTabOrder = ids;
    }

    function toggleTabHidden(id: string): void {
        const hidden = [...(ShellExtras.launcherTabsHidden ?? [])];
        const i = hidden.indexOf(id);
        if (i >= 0)
            hidden.splice(i, 1);
        else
            hidden.push(id);
        ShellExtras.launcherTabsHidden = hidden;
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Ativado")
            configNode: root.targetConfig.launcher
            propertyName: "enabled"
            checked: root.targetConfig.launcher.enabled
            onToggled: {
                root.targetConfig.launcher.enabled = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mostrar ao passar o mouse")
            subtext: Tr.tr("Mostrar quando o cursor chegar na borda da tela")
            configNode: root.targetConfig.launcher
            propertyName: "showOnHover"
            checked: root.targetConfig.launcher.showOnHover
            onToggled: {
                root.targetConfig.launcher.showOnHover = checked;
                root.targetConfig.save();
            }
        }

        TextFieldRow {
            id: prefixRow

            last: true
            label: Tr.tr("Prefixo de ações")
            subtext: Tr.tr("Prefixo usado para executar ações no launcher")
            configNode: root.targetConfig.launcher
            propertyName: "actionPrefix"
            errorText: Tr.tr("O prefixo não pode ser letra nem número")
            value: root.targetConfig.launcher.actionPrefix === ">" ? "" : root.targetConfig.launcher.actionPrefix
            placeholderText: ">"
            maximumLength: 1
            smallField: true
            validate: /^[^a-zA-Z0-9\s]$/
            onEditingFinished: value => {
                if (!field.valid)
                    return;
                root.targetConfig.launcher.actionPrefix = value || ">";
                if (root.targetConfig.launcher.actionPrefix === ">")
                    clear();
                root.targetConfig.save();
            }
        }

        // Display
        SectionHeader {
            text: Tr.tr("Tela")
        }

        StepperRow {
            first: true
            label: Tr.tr("Máximo de itens exibidos")
            configNode: root.targetConfig.launcher
            propertyName: "maxShown"
            value: root.targetConfig.launcher.maxShown
            from: 1
            to: 20
            stepSize: 1
            onMoved: v => {
                root.targetConfig.launcher.maxShown = v;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Máximo de wallpapers")
            configNode: root.targetConfig.launcher
            propertyName: "maxWallpapers"
            value: root.targetConfig.launcher.maxWallpapers
            from: 1
            to: 30
            stepSize: 1
            onMoved: v => {
                root.targetConfig.launcher.maxWallpapers = v;
                root.targetConfig.save();
            }
        }

        StepperRow {
            last: true
            label: Tr.tr("Distância para arrastar")
            subtext: Tr.tr("Pixels arrastados até o launcher abrir")
            configNode: root.targetConfig.launcher
            propertyName: "dragThreshold"
            value: root.targetConfig.launcher.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => {
                root.targetConfig.launcher.dragThreshold = v;
                root.targetConfig.save();
            }
        }

        // Abas da lista de apps
        SectionHeader {
            text: Tr.tr("Abas de categorias")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Abas de categorias")
            subtext: Tr.tr("Recentes, A–Z e categorias acima da lista de apps. Digite \"%1jogos\" para pular para uma aba").arg(GlobalConfig.launcher.actionPrefix)
            checked: ShellExtras.launcherTabs
            onToggled: ShellExtras.launcherTabs = checked
        }

        ToggleRow {
            last: !ShellExtras.launcherTabs
            text: Tr.tr("Mostrar nomes das abas")
            subtext: Tr.tr("Desligado mostra só os ícones")
            enabled: ShellExtras.launcherTabs
            opacity: enabled ? 1 : 0.5
            checked: ShellExtras.launcherTabNames
            onToggled: ShellExtras.launcherTabNames = checked
        }

        Repeater {
            model: ShellExtras.launcherTabs ? Apps.orderedTabDefs : []

            ConnectedRect {
                id: tabRow

                required property var modelData
                required property int index

                readonly property bool tabHidden: (ShellExtras.launcherTabsHidden ?? []).includes(modelData.id)

                Layout.fillWidth: true
                last: index === Apps.orderedTabDefs.length - 1
                implicitHeight: tabRowLayout.implicitHeight + Tokens.padding.small * 2

                RowLayout {
                    id: tabRowLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.large
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: tabRow.modelData.icon
                        color: tabRow.tabHidden ? Colours.palette.m3outline : Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: tabRow.modelData.text
                        color: tabRow.tabHidden ? Colours.palette.m3outline : Colours.palette.m3onSurface
                        font: Tokens.font.body.medium
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "arrow_upward"
                        type: IconButton.Text
                        disabled: tabRow.index === 0
                        onClicked: root.moveTab(tabRow.modelData.id, -1)
                    }

                    IconButton {
                        icon: "arrow_downward"
                        type: IconButton.Text
                        disabled: tabRow.index === Apps.orderedTabDefs.length - 1
                        onClicked: root.moveTab(tabRow.modelData.id, 1)
                    }

                    IconButton {
                        icon: tabRow.tabHidden ? "visibility_off" : "visibility"
                        type: IconButton.Text
                        onClicked: root.toggleTabHidden(tabRow.modelData.id)
                    }
                }
            }
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Comportamento")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Atalhos do Vim")
            subtext: Tr.tr("Navegar pelos resultados com Ctrl+hjkl")
            configNode: root.targetConfig.launcher
            propertyName: "vimKeybinds"
            checked: root.targetConfig.launcher.vimKeybinds
            onToggled: {
                root.targetConfig.launcher.vimKeybinds = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Permitir ações perigosas")
            subtext: Tr.tr("Permitir ações que desligam ou encerram a sessão")
            configNode: root.targetConfig.launcher
            propertyName: "enableDangerousActions"
            checked: root.targetConfig.launcher.enableDangerousActions
            onToggled: {
                root.targetConfig.launcher.enableDangerousActions = checked;
                root.targetConfig.save();
            }
        }

        // Fuzzy search
        SectionHeader {
            text: Tr.tr("Busca aproximada")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Apps")
            configNode: root.targetConfig.launcher.useFuzzy
            propertyName: "apps"
            checked: root.targetConfig.launcher.useFuzzy.apps
            onToggled: {
                root.targetConfig.launcher.useFuzzy.apps = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Ações")
            configNode: root.targetConfig.launcher.useFuzzy
            propertyName: "actions"
            checked: root.targetConfig.launcher.useFuzzy.actions
            onToggled: {
                root.targetConfig.launcher.useFuzzy.actions = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Esquemas")
            configNode: root.targetConfig.launcher.useFuzzy
            propertyName: "schemes"
            checked: root.targetConfig.launcher.useFuzzy.schemes
            onToggled: {
                root.targetConfig.launcher.useFuzzy.schemes = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Variantes")
            configNode: root.targetConfig.launcher.useFuzzy
            propertyName: "variants"
            checked: root.targetConfig.launcher.useFuzzy.variants
            onToggled: {
                root.targetConfig.launcher.useFuzzy.variants = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Wallpapers")
            configNode: root.targetConfig.launcher.useFuzzy
            propertyName: "wallpapers"
            checked: root.targetConfig.launcher.useFuzzy.wallpapers
            onToggled: {
                root.targetConfig.launcher.useFuzzy.wallpapers = checked;
                root.targetConfig.save();
            }
        }
    }
}
