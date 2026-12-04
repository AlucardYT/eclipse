pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services
import qs.i18n

ColumnLayout {
    id: root

    readonly property var variants: [
        {
            name: "tonalspot",
            label: Tr.tr("Tonal Spot")
        },
        {
            name: "vibrant",
            label: Tr.tr("Vibrant")
        },
        {
            name: "expressive",
            label: Tr.tr("Expressive")
        },
        {
            name: "fidelity",
            label: Tr.tr("Fidelity")
        },
        {
            name: "content",
            label: Tr.tr("Content")
        },
        {
            name: "fruitsalad",
            label: Tr.tr("Fruit Salad")
        },
        {
            name: "rainbow",
            label: Tr.tr("Rainbow")
        },
        {
            name: "neutral",
            label: Tr.tr("Neutral")
        },
        {
            name: "monochrome",
            label: Tr.tr("Monochrome")
        }
    ]

    readonly property var walls: Wallpapers.list.filter(w => Wallpapers.getCategoryFor(w) !== "Wallpaper Engine").sort((a, b) => a.name.localeCompare(b.name))
    readonly property var schemes: {
        const list = Schemes.list.map(s => ({
                    name: s.name,
                    flavour: s.flavour,
                    colours: s.colours
                }));
        return list.sort((a, b) => (b.name === "dynamic") - (a.name === "dynamic") || (a.name + a.flavour).localeCompare(b.name + b.flavour));
    }

    function schemeLabel(s: var): string {
        if (s.name === "dynamic")
            return Tr.tr("Wallpaper");
        return Palettes.nameOf(s.name) || s.name.charAt(0).toUpperCase() + s.name.slice(1);
    }

    function flavourLabel(s: var): string {
        if (s.name === "dynamic")
            return s.flavour === "default" ? Tr.tr("soft") : Tr.tr("strong");
        return s.flavour === "default" ? "" : s.flavour;
    }

    function centre(list: ListView, index: int): void {
        if (list.width <= 0 || list.count === 0)
            return;
        list.positionViewAtIndex(Math.max(0, index), ListView.Center);
        list.contentX = Math.max(list.originX, Math.min(list.contentX, list.originX + list.contentWidth - list.width));
    }

    function setScheme(args: list<string>): void {
        Quickshell.execDetached(["eclipse", "scheme", "set"].concat(args));
    }

    spacing: Tokens.spacing.large

    GridLayout {
        Layout.fillWidth: true
        columns: root.width < 820 ? 1 : 2
        rowSpacing: Tokens.spacing.large
        columnSpacing: Tokens.spacing.large

        StyledClippingRect {
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            Layout.fillHeight: true
            implicitHeight: 280
            radius: Tokens.rounding.extraLarge
            color: Colours.tPalette.m3surfaceContainer

            WallpaperView {
                anchors.fill: parent
            }

            StyledRect {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: Tokens.padding.large
                implicitWidth: wallName.implicitWidth + Tokens.padding.large * 2
                implicitHeight: 34
                radius: Tokens.rounding.full
                color: Qt.alpha(Colours.palette.m3surface, 0.85)

                StyledText {
                    id: wallName

                    anchors.centerIn: parent
                    text: Wallpapers.actualCurrent.split("/").pop()
                    font: Tokens.font.label.large
                }
            }
        }

        StyledClippingRect {
            Layout.fillWidth: true
            Layout.preferredWidth: 2
            implicitHeight: modeCol.implicitHeight + Tokens.padding.largeIncreased * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.tPalette.m3surfaceContainer

            MaterialShape {
                x: parent.width - implicitSize * 0.55
                y: -implicitSize * 0.4
                implicitSize: 240
                shape: Colours.light ? MaterialShape.Sunny : MaterialShape.Cookie12Sided
                color: Qt.alpha(Colours.palette.m3primaryContainer, 0.5)
            }

            ColumnLayout {
                id: modeCol

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Tokens.padding.largeIncreased
                spacing: Tokens.spacing.medium

                StyledText {
                    text: Tr.tr("Mode")
                    font: Tokens.font.label.large
                    color: Colours.palette.m3primary
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    Repeater {
                        model: [
                            {
                                mode: "light",
                                label: Tr.tr("Light"),
                                icon: "light_mode"
                            },
                            {
                                mode: "dark",
                                label: Tr.tr("Dark"),
                                icon: "dark_mode"
                            }
                        ]

                        StyledRect {
                            id: modeTile

                            required property var modelData
                            readonly property bool selected: (modelData.mode === "light") === Colours.light

                            Layout.fillWidth: true
                            implicitHeight: 96
                            radius: Tokens.rounding.large
                            color: selected ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHigh

                            Behavior on color {
                                CAnim {}
                            }

                            StateLayer {
                                radius: modeTile.radius
                                color: modeTile.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                onClicked: Colours.setMode(modeTile.modelData.mode)
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: Tokens.spacing.small

                                MaterialIcon {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modeTile.modelData.icon
                                    fill: modeTile.selected ? 1 : 0
                                    fontStyle: Tokens.font.icon.large
                                    color: modeTile.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: modeTile.modelData.label
                                    font: Tokens.font.label.large
                                    color: modeTile.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                }
                            }
                        }
                    }
                }

                StyledText {
                    Layout.topMargin: Tokens.spacing.small
                    text: Tr.tr("Color style")
                    font: Tokens.font.label.large
                    color: Colours.palette.m3primary
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: root.variants

                        ChoiceChip {
                            required property var modelData

                            text: modelData.label
                            selected: Colours.variant === modelData.name
                            onClicked: root.setScheme(["-v", modelData.name])
                        }
                    }
                }
            }
        }
    }

    StyledRect {
        Layout.fillWidth: true
        implicitHeight: wallCol.implicitHeight + Tokens.padding.largeIncreased * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.tPalette.m3surfaceContainer

        ColumnLayout {
            id: wallCol

            anchors.fill: parent
            anchors.margins: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("Wallpapers")
                    font: Tokens.font.label.large
                    color: Colours.palette.m3primary
                }

                StyledText {
                    text: Tr.tr("%1 in the folder").arg(root.walls.length)
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                }
            }

            ListView {
                id: wallList

                Layout.fillWidth: true
                implicitHeight: 112
                orientation: ListView.Horizontal
                spacing: Tokens.spacing.medium
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.walls
                onWidthChanged: root.centre(this, root.walls.findIndex(w => w.path === Wallpapers.actualCurrent))
                onCountChanged: root.centre(this, root.walls.findIndex(w => w.path === Wallpapers.actualCurrent))

                delegate: StyledClippingRect {
                    id: wall

                    required property var modelData
                    readonly property bool current: modelData.path === Wallpapers.actualCurrent

                    implicitWidth: 180
                    implicitHeight: 112
                    radius: current ? Tokens.rounding.large : Tokens.rounding.medium
                    color: Colours.tPalette.m3surfaceContainerHigh

                    Behavior on radius {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }

                    Image {
                        anchors.fill: parent
                        source: `file://${Wallpapers.getThumbnailPath(wall.modelData.path)}`
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 360
                    }

                    StyledRect {
                        anchors.fill: parent
                        radius: wall.radius
                        color: "transparent"
                        border.width: wall.current ? 3 : 0
                        border.color: Colours.palette.m3primary
                    }

                    StateLayer {
                        radius: wall.radius
                        color: Colours.palette.m3onSurface
                        onClicked: Wallpapers.setWallpaper(wall.modelData.path)
                    }
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse
                    onWheel: e => wallList.flick(e.angleDelta.y * 12, 0)
                }
            }
        }
    }

    StyledRect {
        Layout.fillWidth: true
        implicitHeight: schemeCol.implicitHeight + Tokens.padding.largeIncreased * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.tPalette.m3surfaceContainer

        ColumnLayout {
            id: schemeCol

            anchors.fill: parent
            anchors.margins: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.medium

            StyledText {
                text: Tr.tr("Palettes")
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }

            ListView {
                id: schemeList

                Layout.fillWidth: true
                implicitHeight: 156
                orientation: ListView.Horizontal
                spacing: Tokens.spacing.medium
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.schemes
                onWidthChanged: root.centre(this, root.schemes.findIndex(x => x.name === Colours.scheme && x.flavour === Colours.flavour))
                onCountChanged: root.centre(this, root.schemes.findIndex(x => x.name === Colours.scheme && x.flavour === Colours.flavour))

                delegate: Item {
                    id: scheme

                    required property var modelData
                    readonly property bool current: Colours.scheme === modelData.name && Colours.flavour === modelData.flavour
                    readonly property var c: modelData.colours ?? {}

                    implicitWidth: 112
                    implicitHeight: 156

                    StyledRect {
                        id: swatch

                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitWidth: 96
                        implicitHeight: 96
                        radius: scheme.current ? Tokens.rounding.extraLarge : Tokens.rounding.large
                        color: `#${scheme.c.surface ?? "222222"}`
                        border.width: scheme.current ? 3 : 0
                        border.color: Colours.palette.m3primary

                        Behavior on radius {
                            Anim {
                                type: Anim.FastSpatial
                            }
                        }

                        MaterialShape {
                            x: 8
                            y: 8
                            implicitSize: 42
                            shape: MaterialShape.Cookie9Sided
                            color: `#${scheme.c.primary ?? "888888"}`
                        }

                        MaterialShape {
                            x: 54
                            y: 14
                            implicitSize: 32
                            shape: MaterialShape.Clover4Leaf
                            color: `#${scheme.c.secondary ?? "777777"}`
                        }

                        MaterialShape {
                            x: 34
                            y: 54
                            implicitSize: 34
                            shape: MaterialShape.Flower
                            color: `#${scheme.c.tertiary ?? "666666"}`
                        }

                        StateLayer {
                            radius: swatch.radius
                            color: Colours.palette.m3onSurface
                            onClicked: root.setScheme(["-n", scheme.modelData.name, "-f", scheme.modelData.flavour])
                        }
                    }

                    StyledText {
                        id: schemeName

                        anchors.top: swatch.bottom
                        anchors.topMargin: Tokens.spacing.small
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: root.schemeLabel(scheme.modelData)
                        font: Tokens.font.label.large
                        color: scheme.current ? Colours.palette.m3primary : Colours.palette.m3onSurface
                        elide: Text.ElideRight
                    }

                    StyledText {
                        anchors.top: schemeName.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: root.flavourLabel(scheme.modelData)
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse
                    onWheel: e => schemeList.flick(e.angleDelta.y * 12, 0)
                }
            }
        }
    }
}
