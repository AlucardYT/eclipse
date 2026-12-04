pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.modules.launcher.services
import qs.i18n

StyledFlickable {
    id: root

    required property Item panel

    property bool saving: false

    readonly property var variants: [
        {
            name: "tonalspot",
            caption: Tr.tr("Tonal Spot")
        },
        {
            name: "vibrant",
            caption: Tr.tr("Vibrant")
        },
        {
            name: "expressive",
            caption: Tr.tr("Expressive")
        },
        {
            name: "fidelity",
            caption: Tr.tr("Fidelity")
        },
        {
            name: "content",
            caption: Tr.tr("Content")
        },
        {
            name: "fruitsalad",
            caption: Tr.tr("Fruit Salad")
        },
        {
            name: "rainbow",
            caption: Tr.tr("Rainbow")
        },
        {
            name: "neutral",
            caption: Tr.tr("Neutral")
        },
        {
            name: "monochrome",
            caption: Tr.tr("Monochrome")
        }
    ]

    function cardRegion(): string {
        const scr = Quickshell.screens.find(s => s.name === panel.monitor);
        const g = panel.card;
        if (!scr || !g || g.p < 0.99)
            return "";
        const w = Math.round(panel.screenWidth * g.s), h = Math.round(panel.screenHeight * g.s);
        return `${Math.round(scr.x + g.x)},${Math.round(scr.y + g.y)} ${w}x${h}`;
    }

    function setScheme(args: var): void {
        Quickshell.execDetached(["eclipse", "scheme", "set", ...args]);
    }

    readonly property var themeNames: ({
            astra: "Astra",
            catppuccin: "Catppuccin",
            darkgreen: "Dark Green",
            dracula: "Dracula",
            eclipse: "Eclipse",
            everblush: "Everblush",
            everforest: "Everforest",
            gruvbox: "Gruvbox",
            nord: "Nord",
            oldworld: "Old World",
            onedark: "One Dark",
            rosepine: "Rosé Pine",
            shadotheme: "Shadotheme",
            solarized: "Solarized",
            tokyonight: "Tokyo Night"
        })
    readonly property bool dynamic: Colours.scheme === "dynamic"
    readonly property string currentName: dynamic ? Tr.tr("From the wallpaper") : (themeNames[Colours.scheme] ?? (Palettes.nameOf(Colours.scheme) || Colours.scheme))
    readonly property string currentVariant: variants.find(v => v.name === Colours.variant)?.caption ?? ""

    readonly property var themes: {
        const byName = {};
        for (const s of Schemes.list) {
            if (s.name === "dynamic" || Palettes.list[s.name])
                continue;
            const isLight = /light|latte|dawn|day/i.test(s.flavour);
            if (!byName[s.name] || isLight === Colours.currentLight && !byName[s.name].matches)
                byName[s.name] = {
                    s,
                    matches: isLight === Colours.currentLight
                };
        }
        return Object.values(byName).map(v => v.s);
    }

    function colorsOf(s: var): var {
        return [s.colours?.primary, s.colours?.secondary, s.colours?.tertiary].map(c => c ? `#${String(c).replace("#", "")}` : "transparent");
    }

    contentHeight: column.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick

    SmoothWheel {
        goal: root
    }

    ColumnLayout {
        id: column

        width: root.width
        spacing: Tokens.spacing.small

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: currentCard.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surfaceContainerHigh

            ColumnLayout {
                id: currentCard

                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    Swatches {
                        colors: [Colours.palette.m3primary, Colours.palette.m3secondary, Colours.palette.m3tertiary]
                        size: 44
                        edge: Colours.palette.m3surfaceContainerHigh
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: root.currentName
                            font: Tokens.font.title.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: (Colours.currentLight ? Tr.tr("Light") : Tr.tr("Dark")) + (root.dynamic && root.currentVariant ? " · " + root.currentVariant : "")
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }
                    }

                    IconButton {
                        icon: "casino"
                        type: IconButton.Tonal
                        onClicked: root.setScheme(["-r"])
                    }
                }

                StyledRect {
                    id: modePicker

                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3surfaceContainer

                    StyledRect {
                        width: (modePicker.width - 8) / 2
                        height: modePicker.height - 8
                        y: 4
                        x: Colours.currentLight ? 4 : modePicker.width / 2
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary

                        Behavior on x {
                            Anim {
                                type: Anim.DefaultSpatial
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 0

                        Repeater {
                            model: [
                                {
                                    mode: "light",
                                    icon: "light_mode",
                                    label: Tr.tr("Light")
                                },
                                {
                                    mode: "dark",
                                    icon: "dark_mode",
                                    label: Tr.tr("Dark")
                                }
                            ]

                            Item {
                                id: mode

                                required property var modelData
                                readonly property bool selected: (modelData.mode === "light") === Colours.currentLight

                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    color: mode.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    onClicked: root.setScheme(["-m", mode.modelData.mode])
                                }

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.small

                                    MaterialIcon {
                                        text: mode.modelData.icon
                                        fill: mode.selected ? 1 : 0
                                        color: mode.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                                    }

                                    StyledText {
                                        text: mode.modelData.label
                                        color: mode.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                        font: Tokens.font.label.large
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            implicitHeight: Tokens.spacing.small
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small

            SectionHeader {
                first: true
                Layout.topMargin: 0
                Layout.bottomMargin: 0
                text: Tr.tr("Presets")
            }

            IconTextButton {
                visible: Presets.temAnterior
                icon: "undo"
                text: Tr.tr("Undo")
                type: IconTextButton.Text
                onClicked: Presets.undo()
            }

            IconTextButton {
                icon: root.saving ? "close" : "add"
                text: root.saving ? Tr.tr("Cancel") : Tr.tr("Save")
                type: IconTextButton.Tonal
                onClicked: {
                    root.saving = !root.saving;
                    if (root.saving)
                        Qt.callLater(() => presetName.forceActiveFocus());
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.saving
            spacing: Tokens.spacing.small

            StyledTextField {
                id: presetName

                Layout.fillWidth: true
                placeholderText: Tr.tr("Preset name")
                onAccepted: saveButton.clicked()
            }

            IconButton {
                id: saveButton

                icon: "check"
                type: IconButton.Filled
                onClicked: {
                    Presets.salvar(presetName.text || Tr.tr("My look"), root.cardRegion());
                    presetName.text = "";
                    root.saving = false;
                }
            }
        }

        Flickable {
            id: carousel

            readonly property int rows: Presets.visibleList.length > 2 ? 2 : 1
            readonly property real cardL: Math.round(width * 0.47)
            readonly property real cardA: Math.round(cardL * 0.75)

            Layout.fillWidth: true
            implicitHeight: Presets.visibleList.length ? rows * (cardA + Tokens.spacing.small) : emptyState.implicitHeight
            contentWidth: grid.width
            flickableDirection: Flickable.HorizontalFlick
            clip: true

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse
                onWheel: e => carousel.contentX = Math.max(0, Math.min(carousel.contentWidth - carousel.width, carousel.contentX - e.angleDelta.y))
            }

            Grid {
                id: grid

                flow: Grid.TopToBottom
                rows: carousel.rows
                spacing: Tokens.spacing.small

                Repeater {
                    model: Presets.visibleList

                    PresetCard {
                        required property var modelData

                        preset: modelData
                        width: carousel.cardL
                        height: carousel.cardA
                        region: root.cardRegion()
                    }
                }
            }

            StyledText {
                id: emptyState

                width: carousel.width
                visible: !Presets.visibleList.length
                text: Tr.tr("No presets yet. Set things up and tap Save to keep wallpaper, colors, widgets, bar and dock.")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
                wrapMode: Text.WordWrap
                topPadding: Tokens.padding.small
                bottomPadding: Tokens.padding.small
            }
        }

        SectionHeader {
            text: Tr.tr("Wallpaper colors")
        }

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: dynTile.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.large
            color: root.dynamic ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

            Behavior on color {
                CAnim {}
            }

            ColumnLayout {
                id: dynTile

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                Item {
                    Layout.fillWidth: true
                    implicitHeight: dynRow.implicitHeight

                    StateLayer {
                        anchors.margins: -Tokens.padding.small
                        radius: Tokens.rounding.medium
                        onClicked: root.setScheme(["-n", "dynamic"])
                    }

                    RowLayout {
                        id: dynRow

                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: "wallpaper"
                            color: root.dynamic ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.medium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                text: root.dynamic ? Tr.tr("Following wallpaper") : Tr.tr("Use wallpaper colors")
                                color: root.dynamic ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                font: Tokens.font.label.large
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Updates when the wallpaper changes")
                                color: root.dynamic ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.small
                                wrapMode: Text.WordWrap
                            }
                        }

                        MaterialIcon {
                            visible: root.dynamic
                            text: "check_circle"
                            fill: 1
                            color: Colours.palette.m3primary
                        }
                    }
                }

                Flickable {
                    id: chips

                    Layout.fillWidth: true
                    implicitHeight: 36
                    visible: root.dynamic
                    contentWidth: chipsRow.implicitWidth
                    flickableDirection: Flickable.HorizontalFlick
                    clip: true

                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse
                        onWheel: e => chips.contentX = Math.max(0, Math.min(chips.contentWidth - chips.width, chips.contentX - e.angleDelta.y / 2))
                    }

                    Row {
                        id: chipsRow

                        spacing: Tokens.spacing.small

                        Repeater {
                            model: root.variants

                            StyledRect {
                                id: chip

                                required property var modelData
                                readonly property bool selected: Colours.variant === modelData.name

                                implicitHeight: 36
                                implicitWidth: chipLabel.implicitWidth + Tokens.padding.large * 2
                                radius: Tokens.rounding.full
                                color: selected ? Colours.palette.m3primary : "transparent"
                                border.width: selected ? 0 : 1
                                border.color: Qt.alpha(Colours.palette.m3onSecondaryContainer, 0.3)

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    onClicked: root.setScheme(["-v", chip.modelData.name])
                                }

                                StyledText {
                                    id: chipLabel

                                    anchors.centerIn: parent
                                    text: chip.modelData.caption
                                    color: chip.selected ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    font: Tokens.font.label.large
                                }
                            }
                        }
                    }
                }
            }
        }

        PaletteSection {
            Layout.fillWidth: true
        }

        SectionHeader {
            text: Tr.tr("Themes")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.themes

                ThemeOption {
                    required property var modelData

                    label: root.themeNames[modelData.name] ?? modelData.name
                    colors: root.colorsOf(modelData)
                    surface: modelData.colours?.surface ? `#${String(modelData.colours.surface).replace("#", "")}` : Colours.palette.m3surfaceContainerLowest
                    chosen: Colours.scheme === modelData.name
                    onPicked: root.setScheme(["-n", modelData.name, "-f", modelData.flavour])
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Appearance")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Transparency")
            subtext: Tr.tr("Translucent, blurred panels")
            checked: GlobalConfig.appearance.transparency.enabled
            onToggled: {
                GlobalConfig.appearance.transparency.enabled = checked;
                GlobalConfig.save();
            }
        }

        SliderRow {
            visible: GlobalConfig.appearance.transparency.enabled
            label: Tr.tr("Panel opacity")
            valueLabel: Math.round(value * 100) + "%"
            value: GlobalConfig.appearance.transparency.base
            onMoved: v => {
                GlobalConfig.appearance.transparency.base = v;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Pure black")
            subtext: Tr.tr("Black panels for OLED screens")
            checked: GlobalConfig.appearance.pitchBlack
            onToggled: {
                GlobalConfig.appearance.pitchBlack = checked;
                GlobalConfig.save();
            }
        }

        NavRow {
            last: true
            icon: "tune"
            text: Tr.tr("More appearance options")
            subtext: Tr.tr("Video decoder, islands, layer transparency")
            onClicked: root.panel.openNexus(0, 0)
        }
    }

    component Swatches: Item {
        id: swatches

        property var colors: []
        property real size: 36
        property color edge

        implicitWidth: size + (colors.length - 1) * size * 0.32
        implicitHeight: size

        Repeater {
            model: swatches.colors

            Rectangle {
                required property var modelData
                required property int index

                x: index * swatches.size * 0.32
                width: swatches.size
                height: swatches.size
                radius: swatches.size / 2
                color: modelData
                border.width: 2
                border.color: swatches.edge
                z: 3 - index

                Behavior on color {
                    CAnim {}
                }
            }
        }
    }

    component ThemeOption: StyledRect {
        id: theme

        property string label
        property var colors: []
        property color surface
        property bool chosen

        signal picked

        Layout.fillWidth: true
        implicitHeight: 96
        radius: chosen ? Tokens.rounding.extraLarge : Tokens.rounding.large
        color: chosen ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on radius {
            Anim {}
        }

        StateLayer {
            radius: theme.radius
            onClicked: theme.picked()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.small
            spacing: Tokens.spacing.extraSmall

            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tokens.rounding.medium
                color: theme.surface

                Row {
                    anchors.centerIn: parent
                    spacing: 4

                    Repeater {
                        model: theme.colors

                        Rectangle {
                            required property var modelData
                            required property int index

                            width: index === 0 ? 26 : 14
                            height: 14
                            radius: 7
                            color: modelData
                        }
                    }
                }

                MaterialIcon {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 4
                    visible: theme.chosen
                    text: "check_circle"
                    fill: 1
                    color: Colours.palette.m3primary
                    fontStyle: Tokens.font.icon.small
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: theme.label
                horizontalAlignment: Text.AlignHCenter
                color: theme.chosen ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.medium
                fontSizeMode: Text.HorizontalFit
                minimumPointSize: 7
            }
        }
    }
}
