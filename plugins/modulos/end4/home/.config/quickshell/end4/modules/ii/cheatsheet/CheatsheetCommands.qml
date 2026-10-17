pragma ComponentBehavior: Bound

import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell

// Aba "Comandos": atalhos de terminal deste PC. Clicar copia o comando.
Item {
    id: root
    implicitWidth: QsWindow?.window?.screen.width * 0.8 ?? 0
    implicitHeight: QsWindow?.window?.screen.height * 0.8 ?? 0

    property string copied: ""

    readonly property var groups: [
        {
            title: "Terminal",
            items: [
                { cmd: "planeta", desc: "Mostra o fetch animado do planeta de novo" },
                { cmd: "fastfetch", desc: "Fetch normal, sem animação" },
                { cmd: "paru", desc: "Atualiza o sistema (repositórios + AUR)" },
                { cmd: "paru -S <pacote>", desc: "Instala um pacote" },
            ]
        },
        {
            title: "RGB",
            items: [
                { cmd: "consertar-rgb", desc: "Reinicia o OpenRGB e reaplica a cor" },
                { cmd: "caelestia-rgb", desc: "Pinta os LEDs com a cor do wallpaper agora" },
                { cmd: "caelestia-rgb --color RRGGBB", desc: "Pinta os LEDs com uma cor fixa" },
            ]
        },
        {
            title: "Celular e streaming",
            items: [
                { cmd: "celular", desc: "Espelha a tela do celular (scrcpy)" },
                { cmd: "celular parear", desc: "Pareia o celular pela depuração Wi-Fi" },
                { cmd: "hermes-sync-games", desc: "Sincroniza a lista de jogos do Hermes" },
            ]
        },
        {
            title: "Shell e Hyprland",
            items: [
                { cmd: "hyprctl reload", desc: "Recarrega a config do Hyprland" },
                { cmd: "qs -c caelestia ipc call nexus open", desc: "Abre o Nexus (ou Super + I)" },
                { cmd: "qs log -c caelestia", desc: "Log do Caelestia, para achar erros" },
            ]
        },
    ]

    Timer {
        id: copiedTimer
        interval: 1500
        onTriggered: root.copied = ""
    }

    StyledFlickable {
        id: flickable
        anchors.fill: parent
        clip: true
        contentHeight: flow.implicitHeight

        Flow {
            id: flow
            width: flickable.width
            spacing: 24

            Repeater {
                model: root.groups
                delegate: Column {
                    id: group
                    required property var modelData
                    width: (flow.width - flow.spacing) / 2
                    spacing: 8

                    StyledText {
                        text: group.modelData.title
                        font.family: "Rubik"
                        font.pixelSize: Appearance.font.pixelSize.title
                        font.weight: Font.Medium
                        color: Appearance.colors.colPrimary
                    }

                    Repeater {
                        model: group.modelData.items
                        delegate: Rectangle {
                            id: card
                            required property var modelData
                            width: group.width
                            implicitHeight: cardColumn.implicitHeight + 24
                            radius: 16
                            color: mouse.containsMouse ? Appearance.colors.colLayer1Hover : Appearance.colors.colLayer1
                            Behavior on color {
                                animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)
                            }

                            Column {
                                id: cardColumn
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: copyIcon.left
                                anchors.leftMargin: 16
                                anchors.rightMargin: 8
                                spacing: 4

                                KeyboardKey {
                                    key: card.modelData.cmd
                                    pixelSize: Config.options.cheatsheet.fontSize.key
                                }
                                StyledText {
                                    width: parent.width
                                    wrapMode: Text.Wrap
                                    text: card.modelData.desc
                                    font.family: "Rubik"
                                    font.pixelSize: Config.options.cheatsheet.fontSize.comment
                                    color: Appearance.colors.colSubtext
                                }
                            }

                            MaterialSymbol {
                                id: copyIcon
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                iconSize: Appearance.font.pixelSize.larger
                                text: root.copied === card.modelData.cmd ? "check" : "content_copy"
                                color: root.copied === card.modelData.cmd ? Appearance.colors.colPrimary : Appearance.colors.colSubtext
                                opacity: mouse.containsMouse || root.copied === card.modelData.cmd ? 1 : 0.5
                            }

                            MouseArea {
                                id: mouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["wl-copy", card.modelData.cmd]);
                                    root.copied = card.modelData.cmd;
                                    copiedTimer.restart();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
