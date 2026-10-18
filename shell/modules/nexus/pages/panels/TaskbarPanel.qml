pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components.controls
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    readonly property list<MenuItem> positionItems: [
        MenuItem {
            property string value: "top"

            text: Tr.tr("Em cima")
        },
        MenuItem {
            property string value: "bottom"

            text: Tr.tr("Embaixo")
        },
        MenuItem {
            property string value: "left"

            text: Tr.tr("Esquerda")
        },
        MenuItem {
            property string value: "right"

            text: Tr.tr("Direita")
        }
    ]

    title: Tr.tr("Barra de tarefas")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Behaviour
        SectionHeader {
            first: true
            text: Tr.tr("Comportamento")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Fixa")
            subtext: Tr.tr("Manter a barra sempre visível")
            configNode: root.targetConfig.bar
            propertyName: "persistent"
            checked: root.targetConfig.bar.persistent
            onToggled: {
                root.targetConfig.bar.persistent = checked;
                root.targetConfig.save();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            label: Tr.tr("Posição")
            subtext: Tr.tr("Borda da tela onde fica a barra")
            configNode: root.targetConfig.bar
            propertyName: "position"
            active: {
                for (let i = 0; i < positionItems.length; i++) {
                    if (positionItems[i].value === root.targetConfig.bar.position)
                        return positionItems[i];
                }
                return positionItems[0];
            }
            menuItems: positionItems
            onSelected: item => {
                root.targetConfig.bar.position = item.value;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mostrar ao passar o mouse")
            subtext: Tr.tr("Mostrar a barra quando o cursor chegar na borda da tela")
            configNode: root.targetConfig.bar
            propertyName: "showOnHover"
            checked: root.targetConfig.bar.showOnHover
            onToggled: {
                root.targetConfig.bar.showOnHover = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            last: true
            label: Tr.tr("Distância para arrastar")
            subtext: Tr.tr("Pixels arrastados até a barra aparecer")
            configNode: root.targetConfig.bar
            propertyName: "dragThreshold"
            value: root.targetConfig.bar.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => {
                root.targetConfig.bar.dragThreshold = v;
                root.targetConfig.save();
            }
        }

        // Components
        SectionHeader {
            text: Tr.tr("Componentes")
        }

        NavRow {
            first: true
            icon: "view_agenda"
            text: Tr.tr("Componentes da barra de tarefas")
            subtext: Tr.tr("Adicionar, remover ou reordenar componentes")
            onClicked: root.nState.openSubPage(6)
        }

        NavRow {
            icon: "workspaces"
            text: Tr.tr("Áreas de trabalho")
            subtext: Tr.tr("Indicadores, ícones das janelas")
            onClicked: root.nState.openSubPage(7)
        }

        NavRow {
            icon: "web_asset"
            text: Tr.tr("Janela ativa")
            subtext: Tr.tr("Exibição do título, pop-up")
            onClicked: root.nState.openSubPage(8)
        }

        NavRow {
            icon: "dock"
            text: Tr.tr("Dock")
            subtext: Tr.tr("Posição, recoloração")
            onClicked: root.nState.openSubPage(12)
        }

        NavRow {
            icon: "widgets"
            text: Tr.tr("Bandeja")
            subtext: Tr.tr("Ícones da bandeja do sistema")
            onClicked: root.nState.openSubPage(9)
        }

        NavRow {
            icon: "signal_cellular_alt"
            text: Tr.tr("Ícones de status")
            subtext: Tr.tr("Indicadores visíveis")
            onClicked: root.nState.openSubPage(10)
        }

        NavRow {
            icon: "schedule"
            text: Tr.tr("Relógio")
            subtext: Tr.tr("Data, ícone, fundo")
            onClicked: root.nState.openSubPage(11)
        }

        NavRow {
            icon: "code"
            text: Tr.tr("GitHub")
            subtext: Tr.tr("Contribuições, configuração do token")
            onClicked: root.nState.openSubPage(13)
        }

        NavRow {
            last: true
            icon: "music_note"
            text: Tr.tr("Spotify")
            subtext: Tr.tr("Visualizador, tamanho do título, fundo")
            onClicked: root.nState.openSubPage(14)
        }

        // Scroll actions
        SectionHeader {
            text: Tr.tr("Ações de rolagem")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Áreas de trabalho")
            subtext: Tr.tr("Role sobre o indicador para trocar de área de trabalho")
            checked: Config.bar.scrollActions.workspaces
            onToggled: GlobalConfig.bar.scrollActions.workspaces = checked
        }

        ToggleRow {
            text: Tr.tr("Volume")
            subtext: Tr.tr("Role na metade de cima da barra para ajustar o volume")
            checked: Config.bar.scrollActions.volume
            onToggled: GlobalConfig.bar.scrollActions.volume = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Brilho")
            subtext: Tr.tr("Role na metade de baixo da barra para ajustar o brilho")
            checked: Config.bar.scrollActions.brightness
            onToggled: GlobalConfig.bar.scrollActions.brightness = checked
        }
    }
}
