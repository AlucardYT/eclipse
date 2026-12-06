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

ColumnLayout {
    id: root

    required property Item panel

    property string tab: "images"
    property string folder: ""
    property bool lyricsOpen: false

    readonly property var wallpapers: {
        const all = Wallpapers.list ?? [];
        if (folder === "__animados")
            return all.filter(w => Wallpapers.isVideo(w.path) || w.path.endsWith("project.json"));
        if (!folder)
            return all.filter(w => !w.path.endsWith("project.json"));
        return all.filter(w => Wallpapers.colorFolderFor(w) === folder);
    }

    spacing: Tokens.spacing.medium

    Component.onDestruction: Wallpapers.showPreview = false

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        Repeater {
            model: [
                {
                    id: "images",
                    label: Tr.tr("Images"),
                    icon: "image"
                },
                {
                    id: "elements",
                    label: Tr.tr("Elements"),
                    icon: "auto_awesome"
                }
            ]

            StyledRect {
                id: tabItem

                required property var modelData
                readonly property bool chosen: root.tab === modelData.id

                Layout.fillWidth: true
                implicitHeight: 44
                radius: Tokens.rounding.full
                color: chosen ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                StateLayer {
                    onClicked: root.tab = tabItem.modelData.id
                }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: tabItem.modelData.icon
                        fill: tabItem.chosen ? 1 : 0
                        color: tabItem.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        text: tabItem.modelData.label
                        color: tabItem.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.large
                    }
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.tab === "images"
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
            Layout.fillHeight: true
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

    StyledFlickable {
        id: elementList

        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.tab === "elements"

        SmoothWheel {
            goal: elementList
        }

        contentHeight: elements.implicitHeight + Tokens.padding.large
        clip: true
        flickableDirection: Flickable.VerticalFlick

        ColumnLayout {
            id: elements

            width: parent.width
            spacing: Tokens.spacing.extraSmall / 2

            ToggleRow {
                first: true
                text: Tr.tr("Clock")
                subtext: Tr.tr("Big background clock (Eclipse, cookie or digital)")
                checked: E4.Config.options.background.widgets.clock.enable
                onToggled: E4.Config.options.background.widgets.clock.enable = checked
            }

            NavRow {
                icon: "schedule"
                text: Tr.tr("Clock style and position")
                onClicked: root.panel.openNexus(1, 4)
            }

            ToggleRow {
                text: Tr.tr("Lyrics")
                subtext: Tr.tr("Synced lyrics for what's playing")
                checked: GlobalConfig.background.desktopLyrics.enabled
                onToggled: {
                    GlobalConfig.background.desktopLyrics.enabled = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                icon: "lyrics"
                text: Tr.tr("Lyrics style")
                trailingIcon: root.lyricsOpen ? "expand_less" : "expand_more"
                onClicked: root.lyricsOpen = !root.lyricsOpen
            }

            Loader {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.medium
                Layout.bottomMargin: Tokens.spacing.large
                active: root.lyricsOpen
                visible: active

                sourceComponent: LyricsOptions {}
            }

            ToggleRow {
                text: Tr.tr("Visualiser")
                subtext: Tr.tr("Audio bars along the bottom")
                checked: GlobalConfig.background.visualiser.enabled
                onToggled: {
                    GlobalConfig.background.visualiser.enabled = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                icon: "equalizer"
                text: Tr.tr("Visualizer settings")
                onClicked: root.panel.openNexus(1, 3)
            }

            ToggleRow {
                text: Tr.tr("Wallpaper to the beat")
                subtext: Tr.tr("Background pulses with the bass")
                checked: Features.on("wallbeat")
                onToggled: Features.set("wallbeat", checked)
            }

            NavRow {
                icon: "graphic_eq"
                text: Tr.tr("Beat settings")
                onClicked: root.panel.openNexus(1, 5)
            }

            ToggleRow {
                text: Tr.tr("Parallax")
                subtext: Tr.tr("Background slides between workspaces")
                checked: Features.on("parallax")
                onToggled: Features.set("parallax", checked)
            }

            NavRow {
                icon: "3d_rotation"
                text: Tr.tr("Parallax settings")
                onClicked: root.panel.openNexus(1, 6)
            }

            ToggleRow {
                text: Tr.tr("Recolor wallpaper")
                subtext: Tr.tr("Tint the wallpaper with the fixed scheme colors")
                checked: GlobalConfig.background.wallpaperRecolor
                onToggled: {
                    GlobalConfig.background.wallpaperRecolor = checked;
                    GlobalConfig.save();
                }
            }

            NavRow {
                last: true
                icon: "tune"
                text: Tr.tr("More wallpaper options")
                subtext: Tr.tr("Video, pause behind windows, transition")
                onClicked: root.panel.openNexus(0, 0)
            }
        }
    }
}
