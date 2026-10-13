pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components.controls
import qs.modules.nexus.common

PageBase {
    id: root

    readonly property list<MenuItem> positionItems: [
        MenuItem {
            property string value: "top"

            text: qsTr("Em cima")
        },
        MenuItem {
            property string value: "bottom"

            text: qsTr("Embaixo")
        },
        MenuItem {
            property string value: "left"

            text: qsTr("Esquerda")
        },
        MenuItem {
            property string value: "right"

            text: qsTr("Direita")
        }
    ]

    title: qsTr("Barra de tarefas")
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
            text: qsTr("Fixa")
            subtext: qsTr("Manter a barra sempre visível")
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
            label: qsTr("Posição")
            subtext: qsTr("Borda da tela onde fica a barra")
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
            text: qsTr("Mostrar ao passar o mouse")
            subtext: qsTr("Mostrar a barra quando o cursor chegar na borda da tela")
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
            label: qsTr("Distância para arrastar")
            subtext: qsTr("Pixels arrastados até a barra aparecer")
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
            text: qsTr("Componentes da barra de tarefas")
            subtext: qsTr("Adicionar, remover ou reordenar componentes")
            onClicked: root.nState.openSubPage(6)
        }

        NavRow {
            icon: "workspaces"
            text: qsTr("Áreas de trabalho")
            subtext: qsTr("Indicadores, ícones das janelas")
            onClicked: root.nState.openSubPage(7)
        }

        NavRow {
            icon: "web_asset"
            text: qsTr("Janela ativa")
            subtext: qsTr("Exibição do título, pop-up")
            onClicked: root.nState.openSubPage(8)
        }

        NavRow {
            icon: "dock"
            text: qsTr("Dock")
            subtext: qsTr("Posição, recoloração")
            onClicked: root.nState.openSubPage(12)
        }

        NavRow {
            icon: "widgets"
            text: qsTr("Bandeja")
            subtext: qsTr("Ícones da bandeja do sistema")
            onClicked: root.nState.openSubPage(9)
        }

        NavRow {
            icon: "signal_cellular_alt"
            text: qsTr("Ícones de status")
            subtext: qsTr("Indicadores visíveis")
            onClicked: root.nState.openSubPage(10)
        }

        NavRow {
            icon: "schedule"
            text: qsTr("Relógio")
            subtext: qsTr("Data, ícone, fundo")
            onClicked: root.nState.openSubPage(11)
        }

        NavRow {
            icon: "code"
            text: qsTr("GitHub")
            subtext: qsTr("Contribuições, configuração do token")
            onClicked: root.nState.openSubPage(13)
        }

        NavRow {
            last: true
            icon: "music_note"
            text: qsTr("Spotify")
            subtext: qsTr("Visualizador, tamanho do título, fundo")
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
