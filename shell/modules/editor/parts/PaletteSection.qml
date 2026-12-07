pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services
import qs.i18n

ColumnLayout {
    id: root

    property int columns: 3
    property bool editing
    property string editId
    property string slot: "primary"
    property var seeds: ({})

    readonly property var ids: Object.keys(Palettes.list)
    readonly property var slots: [
        {
            role: "primary",
            label: Tr.tr("Primary")
        },
        {
            role: "secondary",
            label: Tr.tr("Secondary")
        },
        {
            role: "tertiary",
            label: Tr.tr("Accent")
        },
        {
            role: "neutral",
            label: Tr.trCtx("Background", "palette")
        }
    ]
    readonly property list<string> presets: ["#E0457B", "#FF7A45", "#FFB020", "#9BCB4F", "#2FBF9A", "#3DB2E0", "#4D7CFF", "#8F6BFF", "#C462E0", "#8A8F98"]

    function hexOf(c: color): string {
        const h = n => Math.round(n * 255).toString(16).padStart(2, "0");
        return (h(c.r) + h(c.g) + h(c.b)).toUpperCase();
    }

    function open(id: string): void {
        editId = id;
        if (id) {
            const p = Palettes.list[id];
            nameField.text = p.name;
            Palettes.previewTint = p.tint !== false;
            seeds = {
                primary: p.primary,
                secondary: p.secondary ?? "",
                tertiary: p.tertiary ?? "",
                neutral: p.neutral ?? ""
            };
        } else {
            const c = Colours.current;
            nameField.text = "";
            Palettes.previewTint = true;
            seeds = {
                primary: hexOf(c.m3primary_paletteKeyColor),
                secondary: hexOf(c.m3secondary_paletteKeyColor),
                tertiary: hexOf(c.m3tertiary_paletteKeyColor),
                neutral: ""
            };
        }
        slot = "primary";
        editing = true;
        Palettes.preview(seeds);
    }

    function close(): void {
        editing = false;
        Palettes.stopPreview();
    }

    function setSeed(role: string, value: string): void {
        const next = Object.assign({}, seeds);
        next[role] = value;
        seeds = next;
        Palettes.preview(seeds);
    }

    spacing: Tokens.spacing.small

    readonly property bool shown: visible && (Window.window?.visible ?? false)

    onShownChanged: if (!shown && editing) close()
    Component.onDestruction: if (editing) Palettes.stopPreview()

    Connections {
        target: Palettes

        function onListChanged(): void {
            Schemes.reload();
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: Tokens.spacing.largeIncreased - root.spacing

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            text: Tr.tr("My palettes")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }

        IconTextButton {
            visible: !root.editing
            icon: "add"
            text: Tr.trCtx("New", "palette")
            type: IconTextButton.Tonal
            onClicked: root.open("")
        }
    }

    GridLayout {
        Layout.fillWidth: true
        visible: !root.editing && root.ids.length > 0
        columns: root.columns
        columnSpacing: Tokens.spacing.small
        rowSpacing: Tokens.spacing.small

        Repeater {
            model: root.ids

            PaletteCard {
                required property string modelData

                Layout.fillWidth: true
                paletteId: modelData
            }
        }

        Repeater {
            model: Math.max(0, root.columns - root.ids.length)

            Item {
                Layout.fillWidth: true
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        Layout.leftMargin: Tokens.padding.small
        visible: !root.editing && !root.ids.length
        text: Tr.tr("Pick your own colors and the whole system follows them.")
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.body.medium
        wrapMode: Text.WordWrap
    }

    StyledRect {
        Layout.fillWidth: true
        visible: root.editing
        implicitHeight: editor.implicitHeight + Tokens.padding.large * 2
        radius: Tokens.rounding.large
        color: Colours.palette.m3surfaceContainerHigh
        border.width: 1
        border.color: Colours.palette.m3outlineVariant

        ColumnLayout {
            id: editor

            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            StyledTextField {
                id: nameField

                Layout.fillWidth: true
                placeholderText: Tr.tr("Palette name")
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Repeater {
                    model: root.slots

                    SlotButton {
                        required property var modelData

                        Layout.fillWidth: true
                        role: modelData.role
                        label: modelData.label
                    }
                }
            }

            ColourPicker {
                Layout.fillWidth: true
                value: root.seeds[root.slot] ? "#" + root.seeds[root.slot] : Colours.palette.m3surfaceContainerHighest
                onPicked: c => root.setSeed(root.slot, root.hexOf(c))
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 0

                Repeater {
                    model: root.presets

                    Item {
                        id: preset

                        required property string modelData

                        Layout.fillWidth: true
                        implicitHeight: 24

                        Rectangle {
                            anchors.centerIn: parent
                            width: 24
                            height: 24
                            radius: 12
                            color: preset.modelData
                            border.width: 1
                            border.color: Colours.palette.m3outlineVariant

                            StateLayer {
                                radius: 12
                                onClicked: root.setSeed(root.slot, preset.modelData.slice(1))
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.medium
                opacity: GlobalConfig.background.wallpaperRecolor ? 1 : 0.5

                MaterialIcon {
                    text: "format_color_fill"
                    color: Colours.palette.m3onSurfaceVariant
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Tint wallpaper")
                        font: Tokens.font.label.large
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: GlobalConfig.background.wallpaperRecolor ? Tr.tr("Wallpaper takes on the palette colors") : Tr.tr("Recoloring is off in Wallpaper & style")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                        wrapMode: Text.WordWrap
                    }
                }

                StyledSwitch {
                    enabled: GlobalConfig.background.wallpaperRecolor
                    checked: Palettes.previewTint
                    onToggled: Palettes.previewTint = checked
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconButton {
                    visible: !!root.editId
                    icon: "delete"
                    type: IconButton.Text
                    onClicked: {
                        Palettes.remove(root.editId);
                        root.close();
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                TextButton {
                    text: Tr.tr("Cancel")
                    type: TextButton.Text
                    onClicked: root.close()
                }

                IconTextButton {
                    icon: "check"
                    text: Tr.tr("Save")
                    type: IconTextButton.Filled
                    onClicked: {
                        const title = nameField.text.trim() || Tr.tr("My palette");
                        Palettes.save(title, root.seeds, root.editId, Palettes.previewTint);
                        root.editing = false;
                    }
                }
            }
        }
    }

    component SlotButton: Item {
        id: slotButton

        required property string role
        required property string label
        readonly property bool selected: root.slot === role
        readonly property string seed: root.seeds[role] ?? ""

        implicitHeight: slotColumn.implicitHeight

        StateLayer {
            anchors.fill: parent
            anchors.margins: -Tokens.padding.extraSmall
            radius: Tokens.rounding.medium
            onClicked: root.slot = slotButton.role
        }

        ColumnLayout {
            id: slotColumn

            anchors.left: parent.left
            anchors.right: parent.right
            spacing: Tokens.spacing.extraSmall

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 44
                implicitHeight: 44
                radius: 22
                color: slotButton.seed ? "#" + slotButton.seed : "transparent"
                border.width: slotButton.selected ? 3 : 1
                border.color: slotButton.selected ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                Behavior on border.width {
                    Anim {}
                }

                MaterialIcon {
                    anchors.centerIn: parent
                    visible: !slotButton.seed
                    text: "auto_awesome"
                    color: Colours.palette.m3onSurfaceVariant
                }

                StyledRect {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: -4
                    implicitWidth: 20
                    implicitHeight: 20
                    radius: 10
                    visible: slotButton.selected && slotButton.role !== "primary" && !!slotButton.seed
                    color: Colours.palette.m3inverseSurface

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "close"
                        color: Colours.palette.m3inverseOnSurface
                        fontStyle: Tokens.font.icon.size(10).build()
                    }

                    StateLayer {
                        radius: 10
                        color: Colours.palette.m3inverseOnSurface
                        onClicked: root.setSeed(slotButton.role, "")
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: slotButton.label
                color: slotButton.selected ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
                fontSizeMode: Text.HorizontalFit
                minimumPointSize: 7
            }
        }
    }

    component PaletteCard: StyledRect {
        id: card

        required property string paletteId
        readonly property var info: Palettes.list[paletteId] ?? {}
        readonly property bool chosen: Colours.scheme === paletteId
        readonly property color backdrop: info.neutral ? "#" + info.neutral : Colours.palette.m3surfaceContainerLowest

        implicitHeight: 96
        radius: chosen ? Tokens.rounding.extraLarge : Tokens.rounding.large
        color: chosen ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on radius {
            Anim {}
        }

        StateLayer {
            radius: card.radius
            onClicked: Palettes.apply(card.paletteId)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.small
            spacing: Tokens.spacing.extraSmall

            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tokens.rounding.medium
                color: card.backdrop

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: Tokens.padding.small
                    spacing: 4

                    Repeater {
                        model: ["primary", "secondary", "tertiary"].filter(r => card.info[r])

                        Rectangle {
                            required property string modelData
                            required property int index

                            width: index === 0 ? 26 : 14
                            height: 14
                            radius: 7
                            color: "#" + card.info[modelData]
                        }
                    }
                }

                Item {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.extraSmall
                    implicitWidth: 24
                    implicitHeight: 24

                    StateLayer {
                        radius: 12
                        color: Colours.on(card.backdrop)
                        onClicked: root.open(card.paletteId)
                    }

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "edit"
                        color: Colours.on(card.backdrop)
                        fontStyle: Tokens.font.icon.size(12).build()
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: card.info.name ?? card.paletteId
                horizontalAlignment: Text.AlignHCenter
                color: card.chosen ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.medium
                elide: Text.ElideRight
            }
        }
    }
}
