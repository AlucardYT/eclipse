pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Barra de ferramentas do editor: as seções (cada uma abre a sua página no painel) e Concluir.
StyledRect {
    id: root

    readonly property var info: ({
            estilo: {
                icone: "palette",
                nome: Tr.tr("Estilo")
            },
            papel: {
                icone: "wallpaper",
                nome: Tr.tr("Papel de parede")
            },
            widgets: {
                icone: "widgets",
                nome: Tr.tr("Widgets")
            },
            barra: {
                icone: "side_navigation",
                nome: Tr.tr("Barra")
            },
            dock: {
                icone: "dock_to_bottom",
                nome: Tr.tr("Dock")
            },
            bloqueio: {
                icone: "lock",
                nome: Tr.tr("Bloqueio")
            }
        })

    // pouco espaço (painel largo): as abas ficam só com o ícone, menos a marcada
    property bool compacto: false

    // a aba marcada (a pílula de fundo desliza até ela)
    property Item abaMarcada: null

    implicitWidth: linha.implicitWidth + Tokens.padding.small * 2
    implicitHeight: 60
    radius: Tokens.rounding.full
    color: Colours.palette.m3surfaceContainer
    border.width: 1
    border.color: Colours.palette.m3outlineVariant

    StyledRect {
        visible: !!root.abaMarcada
        x: linha.x + (root.abaMarcada?.x ?? 0)
        y: linha.y + (root.abaMarcada?.y ?? 0)
        width: root.abaMarcada?.width ?? 0
        height: root.abaMarcada?.height ?? 0
        radius: Tokens.rounding.full
        color: Colours.palette.m3secondaryContainer

        Behavior on x {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on width {
            Anim {
                type: Anim.DefaultSpatial
            }
        }
    }

    RowLayout {
        id: linha

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: Editor.secoes

            StyledRect {
                id: aba

                required property string modelData
                readonly property bool marcada: Editor.secao === modelData

                implicitHeight: 48
                implicitWidth: conteudoAba.implicitWidth + Tokens.padding.large * 2
                radius: Tokens.rounding.full
                color: "transparent"
                onMarcadaChanged: if (marcada)
                    root.abaMarcada = aba
                Component.onCompleted: if (marcada)
                    root.abaMarcada = aba


                StateLayer {
                    color: aba.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    onClicked: {
                        Editor.secao = aba.modelData;
                        Editor.painelAberto = true;
                    }
                }

                RowLayout {
                    id: conteudoAba

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: root.info[aba.modelData].icone
                        color: aba.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        fill: aba.marcada ? 1 : 0
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        visible: !root.compacto || aba.marcada
                        text: root.info[aba.modelData].nome
                        color: aba.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.large
                    }
                }
            }
        }

        Rectangle {
            Layout.leftMargin: Tokens.spacing.small
            Layout.rightMargin: Tokens.spacing.small
            implicitWidth: 1
            implicitHeight: 28
            color: Colours.palette.m3outlineVariant
        }

        IconButton {
            icon: "grid_4x4"
            type: IconButton.Text
            checked: Widgets.gradeAtiva
            isToggle: true
            onClicked: Widgets.definirGrade({
                    ativa: !Widgets.gradeAtiva
                })
        }

        IconButton {
            icon: "undo"
            type: IconButton.Text
            disabled: !Widgets.podeDesfazer
            onClicked: Widgets.desfazer()
        }

        IconButton {
            icon: "redo"
            type: IconButton.Text
            disabled: !Widgets.podeRefazer
            onClicked: Widgets.refazer()
        }

        IconButton {
            icon: Editor.painelAberto ? "right_panel_close" : "right_panel_open"
            type: IconButton.Text
            onClicked: Editor.painelAberto = !Editor.painelAberto
        }

        IconButton {
            icon: "settings"
            type: IconButton.Text
            onClicked: {
                Editor.fechar();
                Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "open"]);
            }
        }

        IconTextButton {
            Layout.rightMargin: Tokens.padding.small
            icon: "check"
            text: Tr.tr("Concluir")
            type: IconTextButton.Filled
            onClicked: Editor.fechar()
        }
    }
}
