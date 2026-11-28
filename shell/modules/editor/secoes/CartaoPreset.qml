pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Um preset no carrossel do Estilo: a prévia da área de trabalho, o nome e as cores.
// Clicar aplica; passando o mouse aparecem "atualizar com o visual atual" e "apagar".
StyledClippingRect {
    id: root

    required property var preset
    property string regiao
    // aplicado e sem mudança de cores ou de wallpaper desde então
    readonly property bool atual: Presets.atual === preset.id && (preset.esquema?.name ?? Colours.scheme) === Colours.scheme && (!preset.wallpaper || preset.wallpaper === Wallpapers.actualCurrent)
    property bool confirmarApagar: false

    radius: atual ? Tokens.rounding.extraLarge : Tokens.rounding.large
    color: atual ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

    Behavior on radius {
        Anim {}
    }

    Behavior on color {
        CAnim {}
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.small
        spacing: Tokens.spacing.extraSmall

        StyledClippingRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.atual ? Tokens.rounding.large : Tokens.rounding.medium
            color: Colours.palette.m3surfaceContainerLowest

            Image {
                anchors.fill: parent
                source: root.preset.previa ? `${root.preset.previa}?${Presets.revisao}` : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                sourceSize.width: 360
            }

            // sem prévia: as cores do preset
            Row {
                anchors.centerIn: parent
                visible: !root.preset.previa
                spacing: -8

                Repeater {
                    model: (root.preset.cores ?? []).slice(0, 3)

                    Rectangle {
                        required property string modelData

                        width: 28
                        height: 28
                        radius: 14
                        color: modelData
                        border.width: 2
                        border.color: Colours.palette.m3surfaceContainerLowest
                    }
                }
            }

            // aplicado: um check num biscoito
            StyledRect {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Tokens.padding.small
                visible: root.atual
                implicitWidth: 28
                implicitHeight: 28
                radius: Tokens.rounding.full
                color: Colours.palette.m3primary

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "check"
                    color: Colours.palette.m3onPrimary
                    fontStyle: Tokens.font.icon.small
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            spacing: Tokens.spacing.extraSmall

            StyledText {
                Layout.fillWidth: true
                text: root.preset.nome
                color: root.atual ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.large
                elide: Text.ElideRight
            }

            Row {
                spacing: -4

                Repeater {
                    model: (root.preset.cores ?? []).slice(0, 3)

                    Rectangle {
                        required property string modelData

                        width: 12
                        height: 12
                        radius: 6
                        color: modelData
                        border.width: 1
                        border.color: root.color
                    }
                }
            }
        }
    }

    StateLayer {
        id: estado

        color: root.atual ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
        onClicked: Presets.aplicar(root.preset.id, true)
    }

    // ações ao passar o mouse
    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: Tokens.padding.small + 4
        spacing: Tokens.spacing.extraSmall
        visible: estado.containsMouse || hoverAcoes.hovered || root.confirmarApagar

        HoverHandler {
            id: hoverAcoes
        }

        IconButton {
            icon: "sync"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            onClicked: Presets.atualizar(root.preset.id, root.regiao)
        }

        IconButton {
            icon: root.confirmarApagar ? "delete_forever" : "delete"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            inactiveColour: root.confirmarApagar ? Colours.palette.m3error : Colours.palette.m3errorContainer
            inactiveOnColour: root.confirmarApagar ? Colours.palette.m3onError : Colours.palette.m3onErrorContainer
            onClicked: {
                if (root.confirmarApagar)
                    Presets.apagar(root.preset.id);
                else
                    root.confirmarApagar = true;
            }
        }
    }

    Timer {
        running: root.confirmarApagar
        interval: 3000
        onTriggered: root.confirmarApagar = false
    }
}
