pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.modules.end4.common as E4
import qs.i18n

// Papel de parede: as imagens (por pasta) e, na outra aba, o que aparece sobre o fundo.
ColumnLayout {
    id: root

    required property Item painel

    property string aba: "imagens"
    property string pasta: ""

    readonly property var lista: {
        const todos = Wallpapers.list ?? [];
        if (pasta === "__animados")
            return todos.filter(w => Wallpapers.isVideo(w.path) || w.path.endsWith("project.json"));
        if (!pasta)
            return todos.filter(w => !w.path.endsWith("project.json"));
        return todos.filter(w => Wallpapers.colorFolderFor(w) === pasta);
    }

    spacing: Tokens.spacing.medium

    Component.onDestruction: Wallpapers.showPreview = false

    // abas da seção
    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        Repeater {
            model: [
                {
                    id: "imagens",
                    nome: Tr.tr("Imagens"),
                    icone: "image"
                },
                {
                    id: "elementos",
                    nome: Tr.tr("Elementos"),
                    icone: "auto_awesome"
                }
            ]

            StyledRect {
                id: abaItem

                required property var modelData
                readonly property bool marcada: root.aba === modelData.id

                Layout.fillWidth: true
                implicitHeight: 44
                radius: Tokens.rounding.full
                color: marcada ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                StateLayer {
                    onClicked: root.aba = abaItem.modelData.id
                }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: abaItem.modelData.icone
                        fill: abaItem.marcada ? 1 : 0
                        color: abaItem.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        text: abaItem.modelData.nome
                        color: abaItem.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.large
                    }
                }
            }
        }
    }

    // ---- imagens ----

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.aba === "imagens"
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconTextButton {
                Layout.fillWidth: true
                icon: "shuffle"
                text: Tr.tr("Aleatório")
                type: IconTextButton.Tonal
                onClicked: Wallpapers.setRandom()
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "travel_explore"
                text: Tr.tr("Baixar mais")
                type: IconTextButton.Tonal
                onClicked: Quickshell.execDetached(["eclipse-wallpapers"])
            }
        }

        // pastas
        ListView {
            Layout.fillWidth: true
            implicitHeight: 36
            orientation: ListView.Horizontal
            spacing: Tokens.spacing.small
            clip: true
            model: ["", ...Wallpapers.colorFolders, "__animados"]

            delegate: StyledRect {
                id: chip

                required property string modelData
                readonly property bool marcado: root.pasta === modelData

                implicitHeight: 36
                implicitWidth: rotulo.implicitWidth + Tokens.padding.large * 2
                radius: Tokens.rounding.full
                color: marcado ? Colours.palette.m3secondaryContainer : "transparent"
                border.width: marcado ? 0 : 1
                border.color: Colours.palette.m3outlineVariant

                StateLayer {
                    onClicked: {
                        root.pasta = chip.modelData;
                        grade.contentY = 0;
                    }
                }

                StyledText {
                    id: rotulo

                    anchors.centerIn: parent
                    text: chip.modelData === "" ? Tr.tr("Todas") : chip.modelData === "__animados" ? Tr.tr("Animados") : chip.modelData.charAt(0).toUpperCase() + chip.modelData.slice(1)
                    color: chip.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.large
                }
            }
        }

        GridView {
            id: grade

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: Math.floor(width / 2)
            cellHeight: Math.round(cellWidth * 0.62)
            model: root.lista
            boundsBehavior: Flickable.StopAtBounds

            RodaSuave {
                alvo: grade
            }

            delegate: Item {
                id: wall

                required property var modelData
                readonly property bool atual: Wallpapers.actualCurrent === modelData.path

                width: grade.cellWidth
                height: grade.cellHeight

                StyledClippingRect {
                    id: molde

                    anchors.fill: parent
                    anchors.margins: Tokens.spacing.extraSmall
                    radius: wall.atual ? Tokens.rounding.extraLarge : Tokens.rounding.medium
                    color: Colours.palette.m3surfaceContainerHigh

                    Behavior on radius {
                        Anim {}
                    }

                    Image {
                        anchors.fill: parent
                        source: wall.modelData ? `file://${Wallpapers.getThumbnailPath(wall.modelData.path)}` : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 320
                        sourceSize.height: 200
                    }

                    MaterialIcon {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.margins: Tokens.padding.small
                        visible: Wallpapers.isVideo(wall.modelData.path)
                        text: "play_circle"
                        fill: 1
                        color: "white"
                        style: Text.Outline
                        styleColor: Qt.alpha("black", 0.3)
                    }

                    StyledRect {
                        anchors.fill: parent
                        visible: wall.atual
                        color: "transparent"
                        radius: molde.radius
                        border.width: 3
                        border.color: Colours.palette.m3primary
                    }

                    StateLayer {
                        color: "white"
                        onClicked: {
                            esperaPrevia.stop();
                            Wallpapers.showPreview = false;
                            Wallpapers.setWallpaper(wall.modelData.path);
                        }
                    }

                    // passar o mouse mostra a imagem no cartão (só imagens; vídeo e cena não)
                    HoverHandler {
                        id: pairarWall

                        onHoveredChanged: {
                            if (hovered && !Wallpapers.isVideo(wall.modelData.path) && !wall.modelData.path.endsWith("project.json") && !wall.atual) {
                                esperaPrevia.restart();
                            } else {
                                esperaPrevia.stop();
                                if (Wallpapers.showPreview && Wallpapers.previewPath === wall.modelData.path)
                                    Wallpapers.showPreview = false;
                            }
                        }
                    }

                    Timer {
                        id: esperaPrevia

                        interval: 350
                        onTriggered: {
                            Wallpapers.previewPath = wall.modelData.path;
                            Wallpapers.showPreview = true;
                        }
                    }
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: grade.count === 0
                text: Tr.tr("Nenhuma imagem aqui")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
            }
        }
    }

    // ---- na área de trabalho ----

    StyledFlickable {
        id: listaElementos

        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.aba === "elementos"

        RodaSuave {
            alvo: listaElementos
        }

        contentHeight: elementos.implicitHeight + Tokens.padding.large
        clip: true
        flickableDirection: Flickable.VerticalFlick

        ColumnLayout {
            id: elementos

            width: parent.width
            spacing: Tokens.spacing.extraSmall / 2

            ToggleRow {
                first: true
                text: Tr.tr("Relógio")
                subtext: Tr.tr("O relógio grande do fundo (Eclipse, cookie ou digital)")
                checked: E4.Config.options.background.widgets.clock.enable
                onToggled: E4.Config.options.background.widgets.clock.enable = checked
            }

            NavRow {
                icon: "schedule"
                text: Tr.tr("Estilo e posição do relógio")
                onClicked: root.painel.abrirNexus(1, 4)
            }

            ToggleRow {
                text: Tr.tr("Letras da música")
                subtext: Tr.tr("A letra sincronizada da música que está tocando")
                checked: GlobalConfig.background.desktopLyrics.enabled
                onToggled: {
                    GlobalConfig.background.desktopLyrics.enabled = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                icon: "lyrics"
                text: Tr.tr("Ajustar letras")
                onClicked: root.painel.abrirNexus(1, 2)
            }

            ToggleRow {
                text: Tr.tr("Visualizador")
                subtext: Tr.tr("Barras do áudio na parte de baixo")
                checked: GlobalConfig.background.visualiser.enabled
                onToggled: {
                    GlobalConfig.background.visualiser.enabled = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                icon: "equalizer"
                text: Tr.tr("Ajustar visualizador")
                onClicked: root.painel.abrirNexus(1, 3)
            }

            ToggleRow {
                text: Tr.tr("Wallpaper no ritmo")
                subtext: Tr.tr("O fundo pulsa com o grave da música")
                checked: ShellExtras.wallBeat
                onToggled: ShellExtras.wallBeat = checked
            }

            NavRow {
                icon: "graphic_eq"
                text: Tr.tr("Ajustar ritmo")
                onClicked: root.painel.abrirNexus(1, 5)
            }

            ToggleRow {
                text: Tr.tr("Paralaxe")
                subtext: Tr.tr("O fundo desliza ao trocar de workspace")
                checked: ShellExtras.parallax
                onToggled: ShellExtras.parallax = checked
            }

            NavRow {
                icon: "3d_rotation"
                text: Tr.tr("Ajustar paralaxe")
                onClicked: root.painel.abrirNexus(1, 6)
            }

            ToggleRow {
                text: Tr.tr("Recolorir o wallpaper")
                subtext: Tr.tr("Tingir o fundo com as cores dos esquemas fixos")
                checked: GlobalConfig.background.wallpaperRecolor
                onToggled: {
                    GlobalConfig.background.wallpaperRecolor = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                last: true
                icon: "tune"
                text: Tr.tr("Mais opções do wallpaper")
                subtext: Tr.tr("Vídeo, pausa atrás de janelas, animação da troca")
                onClicked: root.painel.abrirNexus(0, 0)
            }
        }
    }
}
