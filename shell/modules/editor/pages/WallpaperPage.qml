pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.editor.parts
import qs.i18n

InspectorPage {
    id: root

    property string folder: ""

    readonly property var wallpapers: {
        const all = Wallpapers.list ?? [];
        if (folder === "__animados")
            return all.filter(w => Wallpapers.isVideo(w.path) || w.path.endsWith("project.json"));
        if (!folder)
            return all.filter(w => !w.path.endsWith("project.json"));
        return all.filter(w => Wallpapers.colorFolderFor(w) === folder);
    }

    Component.onDestruction: Wallpapers.showPreview = false

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconTextButton {
                Layout.fillWidth: true
                icon: "shuffle"
                text: Tr.tr("Random")
                type: IconTextButton.Tonal
                onClicked: Wallpapers.setRandom()
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "travel_explore"
                text: Tr.tr("Get more")
                type: IconTextButton.Tonal
                onClicked: Quickshell.execDetached(["eclipse-wallpapers"])
            }
        }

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
                readonly property bool selected: root.folder === modelData

                implicitHeight: 36
                implicitWidth: caption.implicitWidth + Tokens.padding.large * 2
                radius: Tokens.rounding.full
                color: selected ? Colours.palette.m3secondaryContainer : "transparent"
                border.width: selected ? 0 : 1
                border.color: Colours.palette.m3outlineVariant

                StateLayer {
                    onClicked: {
                        root.folder = chip.modelData;
                        grid.contentY = 0;
                    }
                }

                StyledText {
                    id: caption

                    anchors.centerIn: parent
                    text: chip.modelData === "" ? Tr.trCtx("All", "feminine") : chip.modelData === "__animados" ? Tr.tr("Animated") : chip.modelData.charAt(0).toUpperCase() + chip.modelData.slice(1)
                    color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.large
                }
            }
        }

        GridView {
            id: grid

            Layout.fillWidth: true
            implicitHeight: 400
            clip: true
            cellWidth: Math.floor(width / 2)
            cellHeight: Math.round(cellWidth * 0.62)
            model: root.wallpapers
            boundsBehavior: Flickable.StopAtBounds

            SmoothWheel {
                goal: grid
            }

            delegate: Item {
                id: wall

                required property var modelData
                readonly property bool current: Wallpapers.actualCurrent === modelData.path

                width: grid.cellWidth
                height: grid.cellHeight

                StyledClippingRect {
                    id: frame

                    anchors.fill: parent
                    anchors.margins: Tokens.spacing.extraSmall
                    radius: wall.current ? Tokens.rounding.extraLarge : Tokens.rounding.medium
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
                        visible: wall.current
                        color: "transparent"
                        radius: frame.radius
                        border.width: 3
                        border.color: Colours.palette.m3primary
                    }

                    StateLayer {
                        color: "white"
                        onClicked: {
                            previewDelay.stop();
                            Wallpapers.showPreview = false;
                            Wallpapers.setWallpaper(wall.modelData.path);
                        }
                    }

                    HoverHandler {
                        onHoveredChanged: {
                            if (hovered && !Wallpapers.isVideo(wall.modelData.path) && !wall.modelData.path.endsWith("project.json") && !wall.current) {
                                previewDelay.restart();
                            } else {
                                previewDelay.stop();
                                if (Wallpapers.showPreview && Wallpapers.previewPath === wall.modelData.path)
                                    Wallpapers.showPreview = false;
                            }
                        }
                    }

                    Timer {
                        id: previewDelay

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
                visible: grid.count === 0
                text: Tr.tr("No images here")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
            }
        }
    }

    Group {
        title: Tr.tr("Wallpaper")
        icon: "image"

        SchemaRows {
            feature: "appearance"
            groups: ["Wallpaper", "Animated wallpapers"]
        }
    }
}
