pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services

StyledClippingRect {
    id: root

    required property var preset
    property string region
    readonly property bool current: Presets.atual === preset.id && (preset.esquema?.name ?? Colours.scheme) === Colours.scheme && (!preset.wallpaper || preset.wallpaper === Wallpapers.actualCurrent)
    property bool confirmDelete: false

    radius: current ? Tokens.rounding.extraLarge : Tokens.rounding.large
    color: current ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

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
            radius: root.current ? Tokens.rounding.large : Tokens.rounding.medium
            color: Colours.palette.m3surfaceContainerLowest

            Image {
                anchors.fill: parent
                source: root.preset.previa ? `${root.preset.previa}?${Presets.revision}` : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                sourceSize.width: 360
            }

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

            StyledRect {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Tokens.padding.small
                visible: root.current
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
                color: root.current ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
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
        id: stateLayer

        color: root.current ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
        onClicked: Presets.aplicar(root.preset.id, true)
    }

    Row {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: Tokens.padding.small + 4
        spacing: Tokens.spacing.extraSmall
        visible: stateLayer.containsMouse || hoverActions.hovered || root.confirmDelete

        HoverHandler {
            id: hoverActions
        }

        IconButton {
            icon: "sync"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            onClicked: Presets.atualizar(root.preset.id, root.region)
        }

        IconButton {
            icon: root.confirmDelete ? "delete_forever" : "delete"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            inactiveColour: root.confirmDelete ? Colours.palette.m3error : Colours.palette.m3errorContainer
            inactiveOnColour: root.confirmDelete ? Colours.palette.m3onError : Colours.palette.m3onErrorContainer
            onClicked: {
                if (root.confirmDelete)
                    Presets.erase(root.preset.id);
                else
                    root.confirmDelete = true;
            }
        }
    }

    Timer {
        running: root.confirmDelete
        interval: 3000
        onTriggered: root.confirmDelete = false
    }
}
