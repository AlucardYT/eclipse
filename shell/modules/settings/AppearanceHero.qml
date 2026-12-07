pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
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

    readonly property ShellScreen screen: Quickshell.screens.find(s => s.name === SettingsUi.screenName) ?? Quickshell.screens[0] ?? null
    readonly property bool wide: width >= 860
    readonly property bool dynamic: Colours.scheme === "dynamic"
    property bool showPalettes: !dynamic
    property var variantColours: ({})

    readonly property var walls: Wallpapers.list.filter(w => Wallpapers.getCategoryFor(w) !== "Wallpaper Engine").sort((a, b) => a.name.localeCompare(b.name))
    readonly property var palettes: Schemes.list.filter(s => s.name !== "dynamic").map(s => ({
                name: s.name,
                flavour: s.flavour,
                colours: s.colours
            })).sort((a, b) => (a.name + a.flavour).localeCompare(b.name + b.flavour))

    function paletteLabel(s: var): string {
        const base = Palettes.nameOf(s.name) || s.name.charAt(0).toUpperCase() + s.name.slice(1);
        return s.flavour === "default" ? base : `${base} ${s.flavour}`;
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

    function pickMode(index: int): void {
        if (index === 2) {
            ShellExtras.autoMode = true;
            Colours.applyAutoMode();
            return;
        }
        ShellExtras.autoMode = false;
        Colours.setMode(index === 0 ? "light" : "dark");
    }

    function loadVariants(): void {
        variantProc.command = ["python3", Quickshell.shellPath("utils/scripts/scheme-variants.py"), Colours.currentLight ? "light" : "dark"];
        variantProc.running = true;
    }

    spacing: Tokens.spacing.large

    Component.onCompleted: loadVariants()

    Connections {
        target: Colours

        function onCurrentLightChanged(): void {
            root.loadVariants();
        }

        function onSchemeChanged(): void {
            root.showPalettes = !root.dynamic;
        }
    }

    Connections {
        target: Wallpapers

        function onActualCurrentChanged(): void {
            variantDelay.restart();
        }
    }

    Timer {
        id: variantDelay

        interval: 1500
        onTriggered: root.loadVariants()
    }

    Process {
        id: variantProc

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.variantColours = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: root.wide ? 2 : 1
        rowSpacing: Tokens.spacing.large
        columnSpacing: Tokens.spacing.large

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 3
            Layout.alignment: Qt.AlignTop
            spacing: Tokens.spacing.large

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                RowLayout {
                    Layout.leftMargin: Tokens.padding.small
                    spacing: Tokens.spacing.small

                    StyledRect {
                        implicitWidth: 8
                        implicitHeight: 8
                        radius: 4
                        color: Colours.palette.m3primary

                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            running: !Settings.get("appearance.reducedMotion")

                            NumberAnimation {
                                to: 0.3
                                duration: 800
                                easing.type: Easing.InOutSine
                            }

                            NumberAnimation {
                                to: 1
                                duration: 800
                                easing.type: Easing.InOutSine
                            }
                        }
                    }

                    StyledText {
                        text: Tr.tr("Live preview · %1").arg(Wallpapers.actualCurrent.split("/").pop())
                        font: Tokens.font.body.small
                        color: Colours.palette.m3onSurfaceVariant
                        elide: Text.ElideRight
                    }
                }

                StyledClippingRect {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(width * (root.screen?.height ?? 9) / Math.max(1, root.screen?.width ?? 16))
                    radius: Tokens.rounding.extraLarge
                    color: Colours.tPalette.m3surfaceContainer

                    WallpaperView {
                        id: wallLayer

                        anchors.fill: parent
                    }

                    MiniShell {
                        anchors.fill: parent
                        visible: root.screen !== null
                        screen: root.screen
                        backdrop: wallLayer
                        onPicked: page => SettingsUi.go(page)
                    }
                }
            }

            Card {
                title: Tr.tr("Wallpaper")
                note: Tr.tr("%1 in the folder").arg(root.walls.length)
                action: Tr.tr("See all")
                onActionClicked: SettingsUi.push("appearance/wallpaper/all", {})

                ListView {
                    id: wallList

                    Layout.fillWidth: true
                    implicitHeight: 84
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

                        implicitWidth: 134
                        implicitHeight: 84
                        radius: current ? Tokens.rounding.extraLarge : Tokens.rounding.medium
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
                            sourceSize.width: 268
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

            Card {
                title: Tr.tr("Mode")
                note: ShellExtras.autoMode ? (Colours.currentLight ? Tr.tr("Light now · dark at 18:00") : Tr.tr("Dark now · light at 6:00")) : ""

                Segmented {
                    Layout.fillWidth: true
                    current: ShellExtras.autoMode ? 2 : Colours.currentLight ? 0 : 1
                    model: [
                        {
                            label: Tr.tr("Light"),
                            icon: "light_mode"
                        },
                        {
                            label: Tr.tr("Dark"),
                            icon: "dark_mode"
                        },
                        {
                            label: Tr.tr("Automatic"),
                            icon: "brightness_auto"
                        }
                    ]
                    onPicked: index => root.pickMode(index)
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 2
            Layout.alignment: Qt.AlignTop
            spacing: Tokens.spacing.large

            Card {
                title: Tr.tr("Colors")
                note: root.dynamic ? Tr.tr("From the wallpaper") : root.paletteLabel({
                    name: Colours.scheme,
                    flavour: Colours.flavour
                })

                Segmented {
                    Layout.fillWidth: true
                    current: root.showPalettes ? 1 : 0
                    model: [
                        {
                            label: Tr.tr("Wallpaper"),
                            icon: "wallpaper"
                        },
                        {
                            label: Tr.tr("Palettes"),
                            icon: "palette"
                        }
                    ]
                    onPicked: index => {
                        root.showPalettes = index === 1;
                        if (index === 0 && !root.dynamic)
                            root.setScheme(["-n", "dynamic", "-f", "default"]);
                    }
                }

                GridLayout {
                    id: swatchGrid

                    readonly property int count: root.showPalettes ? root.palettes.length : root.variants.length

                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.small
                    columns: width > 420 ? 3 : 2
                    rowSpacing: Tokens.spacing.small
                    columnSpacing: Tokens.spacing.small

                    Repeater {
                        model: root.showPalettes ? root.palettes : root.variants

                        SwatchChip {
                            required property var modelData
                            required property int index

                            readonly property var c: root.showPalettes ? (modelData.colours ?? {}) : (root.variantColours[modelData.name] ?? {})

                            Layout.fillWidth: true
                            Layout.columnSpan: index === swatchGrid.count - 1 ? swatchGrid.columns - index % swatchGrid.columns : 1
                            label: root.showPalettes ? root.paletteLabel(modelData) : (modelData.label ?? "")
                            primary: root.showPalettes ? `#${c.primary ?? "888888"}` : (c.primary ?? Colours.palette.m3primary)
                            secondary: root.showPalettes ? `#${c.secondary ?? "777777"}` : (c.secondary ?? Colours.palette.m3secondary)
                            tertiary: root.showPalettes ? `#${c.tertiary ?? "666666"}` : (c.tertiary ?? Colours.palette.m3tertiary)
                            selected: root.showPalettes ? Colours.scheme === modelData.name && Colours.flavour === modelData.flavour : root.dynamic && Colours.variant === modelData.name
                            onClicked: {
                                if (root.showPalettes)
                                    root.setScheme(["-n", modelData.name, "-f", modelData.flavour]);
                                else if (root.dynamic)
                                    root.setScheme(["-v", modelData.name]);
                                else
                                    root.setScheme(["-n", "dynamic", "-f", "default", "-v", modelData.name]);
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.small
                    visible: !root.showPalettes
                    spacing: Tokens.spacing.medium

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Deeper backgrounds")
                        font: Tokens.font.body.medium
                    }

                    StyledSwitch {
                        checked: root.dynamic && Colours.flavour === "hard"
                        onToggled: root.setScheme(["-n", "dynamic", "-f", checked ? "hard" : "default"])
                    }
                }
            }

            Card {
                title: Tr.tr("Effects")

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Transparency")
                        font: Tokens.font.body.medium
                    }

                    StyledSwitch {
                        checked: Settings.get("appearance.transparency") === true
                        onToggled: Settings.set("appearance.transparency", checked)
                    }
                }

                Fader {
                    label: Tr.tr("Panel opacity")
                    setting: "appearance.transparencyBase"
                }

                Fader {
                    label: Tr.tr("Card opacity")
                    setting: "appearance.transparencyLayers"
                }
            }
        }
    }

    component Fader: ColumnLayout {
        id: fader

        property string label
        property string setting

        Layout.fillWidth: true
        enabled: Settings.get("appearance.transparency") === true
        opacity: enabled ? 1 : 0.45
        spacing: 0

        Behavior on opacity {
            Anim {}
        }

        RowLayout {
            Layout.fillWidth: true

            StyledText {
                Layout.fillWidth: true
                text: fader.label
                font: Tokens.font.body.medium
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledRect {
                implicitWidth: Math.max(56, faderValue.implicitWidth + Tokens.padding.medium * 2)
                implicitHeight: 26
                radius: Tokens.rounding.full
                color: Colours.tPalette.m3surfaceContainerHighest

                StyledText {
                    id: faderValue

                    anchors.centerIn: parent
                    text: `${Math.round(faderSlider.value * 100)}%`
                    font: Tokens.font.label.large
                }
            }
        }

        StyledSlider {
            id: faderSlider

            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            implicitHeight: Tokens.padding.medium * 2
            radius: Tokens.rounding.small
            value: Settings.get(fader.setting) ?? 0
            onReleased: v => Settings.set(fader.setting, Math.round(v * 100) / 100)
        }
    }

    component Card: StyledRect {
        id: card

        property string title
        property string note
        property string action
        default property alias body: cardCol.data

        signal actionClicked

        Layout.fillWidth: true
        implicitHeight: cardCol.implicitHeight + Tokens.padding.largeIncreased * 2
        radius: Tokens.rounding.extraLarge
        color: Colours.tPalette.m3surfaceContainer

        ColumnLayout {
            id: cardCol

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.medium

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium

                StyledText {
                    text: card.title
                    font: Tokens.font.title.small
                    color: Colours.palette.m3onSurface
                }

                Item {
                    Layout.fillWidth: true
                }

                StyledText {
                    visible: text !== ""
                    text: card.note
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                }

                TextButton {
                    visible: card.action !== ""
                    text: card.action
                    type: TextButton.Text
                    onClicked: card.actionClicked()
                }
            }
        }
    }

    component Segmented: StyledRect {
        id: seg

        property var model: []
        property int current: -1

        signal picked(index: int)

        implicitHeight: 44
        radius: Tokens.rounding.full
        color: "transparent"
        border.width: 1
        border.color: Colours.palette.m3outline
        clip: true

        RowLayout {
            anchors.fill: parent
            anchors.margins: 1
            spacing: 0

            Repeater {
                model: seg.model

                Item {
                    id: segItem

                    required property var modelData
                    required property int index
                    readonly property bool on: index === seg.current

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    StyledRect {
                        anchors.fill: parent
                        topLeftRadius: segItem.index === 0 ? seg.radius : 0
                        bottomLeftRadius: segItem.index === 0 ? seg.radius : 0
                        topRightRadius: segItem.index === seg.model.length - 1 ? seg.radius : 0
                        bottomRightRadius: segItem.index === seg.model.length - 1 ? seg.radius : 0
                        color: segItem.on ? Colours.palette.m3secondaryContainer : "transparent"

                        Behavior on color {
                            CAnim {}
                        }

                        StateLayer {
                            radius: 0
                            color: segItem.on ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            onClicked: seg.picked(segItem.index)
                        }
                    }

                    Rectangle {
                        visible: segItem.index > 0
                        width: 1
                        height: parent.height
                        color: Colours.palette.m3outline
                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: segItem.on ? "check" : (segItem.modelData.icon ?? "")
                            visible: text !== "" && segItem.width >= segLabel.implicitWidth + implicitWidth + Tokens.spacing.small + Tokens.padding.medium * 2
                            fontStyle: Tokens.font.icon.small
                            color: segItem.on ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            id: segLabel

                            anchors.verticalCenter: parent.verticalCenter
                            text: segItem.modelData.label
                            font: Tokens.font.label.large
                            color: segItem.on ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        }
                    }
                }
            }
        }
    }

    component SwatchChip: StyledRect {
        id: chip

        property string label
        property color primary
        property color secondary
        property color tertiary
        property bool selected

        signal clicked

        implicitHeight: 60
        radius: selected ? Tokens.rounding.extraLarge : Tokens.rounding.medium
        color: selected ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHigh

        Behavior on radius {
            Anim {
                type: Anim.FastSpatial
            }
        }

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            radius: chip.radius
            color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
            onClicked: chip.clicked()
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.medium
            anchors.rightMargin: Tokens.padding.small
            spacing: Tokens.spacing.small

            Item {
                implicitWidth: 34
                implicitHeight: 34
                rotation: chip.selected ? 90 : 0

                Behavior on rotation {
                    Anim {
                        type: Anim.DefaultSpatial
                    }
                }

                StyledRect {
                    anchors.centerIn: parent
                    visible: chip.selected
                    implicitWidth: 42
                    implicitHeight: 42
                    radius: 21
                    color: "transparent"
                    border.width: 2
                    border.color: Colours.palette.m3primary
                }

                StyledClippingRect {
                    anchors.fill: parent
                    radius: 17
                    color: chip.primary

                    StyledRect {
                        y: parent.height / 2
                        width: parent.width / 2
                        height: parent.height / 2
                        color: chip.secondary
                    }

                    StyledRect {
                        x: parent.width / 2
                        y: parent.height / 2
                        width: parent.width / 2
                        height: parent.height / 2
                        color: chip.tertiary
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: chip.label
                font: Tokens.font.body.medium
                color: chip.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }
}
