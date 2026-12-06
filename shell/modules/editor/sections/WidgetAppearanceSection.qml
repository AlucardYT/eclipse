pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.modules.widgets.ii as II
import qs.i18n

StyledFlickable {
    id: root

    readonly property string id_: Widgets.selectedId
    readonly property var instance: Widgets.instancias.find(i => i.id === id_) ?? null
    readonly property var entry: instance ? Widgets.byType[instance.tipo] : null
    readonly property var ap: instance?.opcoes?.aparencia ?? ({})

    readonly property var tints: [
        {
            id: "",
            label: Tr.tr("Original"),
            color: "transparent"
        },
        {
            id: "primaria",
            label: Tr.tr("Primary"),
            color: Colours.palette.m3primary
        },
        {
            id: "secundaria",
            label: Tr.tr("Secondary"),
            color: Colours.palette.m3secondary
        },
        {
            id: "terciaria",
            label: Tr.tr("Tertiary"),
            color: Colours.palette.m3tertiary
        },
        {
            id: "branco",
            label: Tr.tr("White"),
            color: "#ffffff"
        },
        {
            id: "preto",
            label: Tr.tr("Black"),
            color: "#101010"
        }
    ]

    readonly property var ids: Widgets.alvos(id_)
    readonly property var photoIds: ids.filter(i => Widgets.byType[Widgets.instancias.find(w => w.id === i)?.tipo]?.categoria === "Photo")
    readonly property string photo: instance?.opcoes?.imagePath ?? ""
    readonly property bool cookie: instance?.tipo === "clock_cookie" && II.Config.ready
    readonly property var cookieOpts: II.Config.options.background.widgets.clock_cookie
    readonly property bool lyrics: instance?.tipo === "eclipse_letras"

    function setPhoto(path: string): void {
        Widgets.batched(() => photoIds.forEach(i => Widgets.setOption(i, "imagePath", path || undefined)));
    }
    function forAll(fn: var): void {
        const l = ids;
        if (l.length === 1)
            fn(l[0]);
        else
            Widgets.batched(() => l.forEach(fn));
    }
    function apply(fields: var): void {
        if (ids.length === 1)
            return Widgets.setAppearance(id_, fields);
        Widgets._store(`aparencia:${ids.join(",")}:${Object.keys(fields).join(",")}`);
        Widgets._batch = true;
        ids.forEach(i => Widgets.setAppearance(i, fields));
        Widgets._batch = false;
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
        spacing: Tokens.spacing.extraSmall / 2

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            spacing: Tokens.spacing.small

            IconButton {
                icon: "arrow_back"
                type: IconButton.Tonal
                onClicked: Widgets.selectedId = ""
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.ids.length > 1 ? Tr.tr("%1 widgets").arg(root.ids.length) : root.entry ? Tr.tr(root.entry.nome) : ""
                    font: Tokens.font.title.medium
                    elide: Text.ElideRight
                }

                StyledText {
                    text: root.ids.length > 1 ? Tr.tr("Changes apply to all") : Tr.tr("Selected widget")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            columns: 4
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            ToolAction {
                icon: "content_copy"
                label: Tr.tr("Duplicate")
                onActivated: root.forAll(i => Widgets.duplicate(i))
            }

            ToolAction {
                icon: "flip_to_front"
                label: Tr.tr("Bring to front")
                onActivated: root.forAll(i => Widgets.bringToFront(i))
            }

            ToolAction {
                icon: "flip_to_back"
                label: Tr.tr("Send to back")
                onActivated: root.forAll(i => Widgets.sendToBack(i))
            }

            ToolAction {
                icon: (root.ap.locked ?? false) ? "lock" : "lock_open"
                label: (root.ap.locked ?? false) ? Tr.tr("Locked") : Tr.trCtx("Lock", "widget")
                chosen: root.ap.locked ?? false
                onActivated: root.apply({
                        locked: !(root.ap.locked ?? false)
                    })
            }

            ToolAction {
                icon: "contrast"
                label: (root.ap.invertido ?? false) ? Tr.tr("Normal") : Tr.tr("Invert")
                chosen: root.ap.invertido ?? false
                onActivated: root.apply({
                        invertido: !(root.ap.invertido ?? false)
                    })
            }

            ToolAction {
                icon: root.ap.fundo === "nenhum" ? "layers_clear" : "layers"
                label: root.ap.fundo === "nenhum" ? Tr.tr("No background") : Tr.trCtx("Background", "widget fill")
                chosen: root.ap.fundo === "nenhum"
                onActivated: root.apply({
                        fundo: root.ap.fundo === "nenhum" ? "padrao" : "nenhum"
                    })
            }

            ToolAction {
                icon: "fit_screen"
                label: Tr.tr("Original")
                onActivated: root.forAll(i => Widgets.originalSize(i))
            }

            ToolAction {
                icon: "delete"
                label: Tr.tr("Remove")
                danger: true
                onActivated: root.forAll(i => Widgets.remover(i))
            }
        }

        SectionHeader {
            first: true
            visible: root.photoIds.length > 0
            text: Tr.trCtx("Photo", "widget section")
        }

        StyledRect {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            visible: root.photoIds.length > 0
            implicitHeight: photoRow.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHigh

            RowLayout {
                id: photoRow

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                StyledClippingRect {
                    implicitWidth: 72
                    implicitHeight: 72
                    radius: Tokens.rounding.medium
                    color: Colours.palette.m3surfaceContainerHighest

                    Image {
                        anchors.fill: parent
                        source: root.photo ? "file://" + root.photo : Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)
                        sourceSize: Qt.size(144, 144)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    StyledText {
                        Layout.fillWidth: true
                        text: root.photo ? root.photo.split("/").pop() : Tr.tr("Showing the wallpaper")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                        elide: Text.ElideMiddle
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        IconTextButton {
                            icon: "add_photo_alternate"
                            text: Tr.tr("Choose image")
                            type: IconTextButton.Tonal
                            onClicked: photoPicker.open()
                        }

                        IconTextButton {
                            visible: !!root.photo
                            icon: "wallpaper"
                            text: Tr.tr("Use wallpaper")
                            type: IconTextButton.Text
                            onClicked: root.setPhoto("")
                        }
                    }
                }
            }

            FileDialog {
                id: photoPicker

                title: Tr.tr("Choose a photo")
                filterLabel: Tr.tr("Images")
                filters: Images.validImageExtensions
                onAccepted: path => root.setPhoto(path)
            }
        }

        SectionHeader {
            first: true
            visible: root.cookie
            text: Tr.trCtx("Clock", "widget section")
        }

        Loader {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            active: root.cookie
            visible: active

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.extraSmall / 2

                ChipRow {
                    first: true
                    label: Tr.tr("Shape")
                    values: ["cookie", "sine"]
                    labels: [Tr.tr("Cookie"), Tr.tr("Wavy")]
                    current: root.cookieOpts.backgroundStyle === "sine" ? "sine" : "cookie"
                    onPicked: v => root.cookieOpts.backgroundStyle = v
                }

                StepperRow {
                    Layout.fillWidth: true
                    label: Tr.tr("Cookie sides")
                    subtext: Tr.tr("0 makes the clock round")
                    from: 0
                    to: 36
                    value: root.cookieOpts.sides
                    onMoved: v => root.cookieOpts.sides = Math.round(v)
                }

                ChipRow {
                    label: Tr.tr("Dial")
                    values: ["full", "numbers", "dots", "none"]
                    labels: [Tr.tr("Full"), Tr.tr("Numbers"), Tr.tr("Dots"), Tr.tr("None")]
                    current: root.cookieOpts.dialNumberStyle
                    onPicked: v => root.cookieOpts.dialNumberStyle = v
                }

                ChipRow {
                    label: Tr.tr("Hour hand")
                    values: ["fill", "classic", "hollow", "hide"]
                    labels: [Tr.tr("Filled"), Tr.tr("Classic"), Tr.tr("Hollow"), Tr.tr("Hide")]
                    current: root.cookieOpts.hourHandStyle
                    onPicked: v => root.cookieOpts.hourHandStyle = v
                }

                ChipRow {
                    label: Tr.tr("Minute hand")
                    values: ["medium", "classic", "thin", "bold", "hide"]
                    labels: [Tr.tr("Medium"), Tr.tr("Classic"), Tr.tr("Thin"), Tr.tr("Thick"), Tr.tr("Hide")]
                    current: root.cookieOpts.minuteHandStyle
                    onPicked: v => root.cookieOpts.minuteHandStyle = v
                }

                ChipRow {
                    label: Tr.tr("Second hand")
                    values: ["dot", "line", "classic", "hide"]
                    labels: [Tr.tr("Dot"), Tr.tr("Line"), Tr.tr("Classic"), Tr.tr("Hide")]
                    current: root.cookieOpts.secondHandStyle
                    onPicked: v => root.cookieOpts.secondHandStyle = v
                }

                ChipRow {
                    label: Tr.tr("Date")
                    values: ["bubble", "border", "rect", "hide"]
                    labels: [Tr.tr("Bubble"), Tr.tr("Border"), Tr.tr("Rectangle"), Tr.tr("Hide")]
                    current: root.cookieOpts.dateStyle
                    onPicked: v => root.cookieOpts.dateStyle = v
                }

                ToggleRow {
                    text: Tr.tr("Date inside the clock")
                    checked: root.cookieOpts.dateInClock
                    onToggled: root.cookieOpts.dateInClock = checked
                }

                ToggleRow {
                    text: Tr.tr("Hour indicators")
                    checked: root.cookieOpts.timeIndicators
                    onToggled: root.cookieOpts.timeIndicators = checked
                }

                ToggleRow {
                    text: Tr.tr("Hour marks")
                    checked: root.cookieOpts.hourMarks
                    onToggled: root.cookieOpts.hourMarks = checked
                }

                ToggleRow {
                    last: true
                    text: Tr.tr("Spin constantly")
                    checked: root.cookieOpts.constantlyRotate
                    onToggled: root.cookieOpts.constantlyRotate = checked
                }
            }
        }

        SectionHeader {
            first: true
            visible: root.lyrics
            text: Tr.trCtx("Lyrics", "widget section")
        }

        Loader {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            active: root.lyrics
            visible: active

            sourceComponent: LyricsOptions {}
        }

        SectionHeader {
            first: true
            visible: root.ids.length > 1
            text: Tr.tr("Align")
        }

        StyledRect {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            visible: root.ids.length > 1
            implicitHeight: 56
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHigh

            RowLayout {
                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: [
                        {
                            i: "align_horizontal_left",
                            m: "esquerda"
                        },
                        {
                            i: "align_horizontal_center",
                            m: "centroH"
                        },
                        {
                            i: "align_horizontal_right",
                            m: "direita"
                        },
                        {
                            i: "align_vertical_top",
                            m: "topo"
                        },
                        {
                            i: "align_vertical_center",
                            m: "centroV"
                        },
                        {
                            i: "align_vertical_bottom",
                            m: "base"
                        },
                        {
                            i: "horizontal_distribute",
                            m: "dx"
                        },
                        {
                            i: "vertical_distribute",
                            m: "dy"
                        }
                    ]

                    IconButton {
                        required property var modelData

                        icon: modelData.i
                        type: IconButton.Text
                        disabled: (modelData.m === "dx" || modelData.m === "dy") && root.ids.length < 3
                        onClicked: {
                            if (modelData.m === "dx")
                                Widgets.distribute(root.ids, "x");
                            else if (modelData.m === "dy")
                                Widgets.distribute(root.ids, "y");
                            else
                                Widgets.align(root.ids, modelData.m);
                        }
                    }
                }
            }
        }

        IconTextButton {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            visible: !!root.entry?.nexus
            inactiveColour: Colours.palette.m3primaryContainer
            inactiveOnColour: Colours.palette.m3onPrimaryContainer
            verticalPadding: Tokens.padding.small
            text: Tr.tr("Colors, style, text…")
            icon: "tune"
            onClicked: {
                const n = root.entry.nexus;
                Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "openPage", String(n[0]), String(n[1])]);
            }
        }

        SliderRow {
            first: true
            label: Tr.tr("Size")
            valueLabel: Math.round((root.instance?.escala ?? 1) * 100) + "%"
            value: ((root.instance?.escala ?? 1) - 0.4) / 2.6
            onMoved: v => {
                const e = Math.round((0.4 + v * 2.6) * 20) / 20;
                if (root.ids.length === 1)
                    return Widgets.escalar(root.id_, e, 0.5, 0.5);
                Widgets._store("escalar:" + root.ids.join(","));
                Widgets._batch = true;
                root.ids.forEach(i => Widgets.escalar(i, e, 0.5, 0.5));
                Widgets._batch = false;
            }
        }

        SliderRow {
            last: true
            label: Tr.tr("Opacity")
            valueLabel: Math.round((root.ap.opacidade ?? 1) * 100) + "%"
            value: ((root.ap.opacidade ?? 1) - 0.15) / 0.85
            onMoved: v => root.apply({
                    opacidade: Math.round((0.15 + v * 0.85) * 100) / 100
                })
        }

        SectionHeader {
            text: Tr.trCtx("Background", "widget fill")
        }

        ToggleRow {
            first: true
            last: !(root.ap.desfoque ?? false)
            text: Tr.tr("System glass")
            subtext: Tr.tr("Same color, transparency and blur as the dock and panels")
            checked: root.ap.desfoque ?? false
            onToggled: root.apply({
                    desfoque: checked
                })
        }

        SliderRow {
            visible: root.ap.desfoque ?? false
            last: true
            label: Tr.tr("Rounding")
            valueLabel: Math.round(root.ap.radiusValue ?? Tokens.rounding.large) + " px"
            value: (root.ap.radiusValue ?? Tokens.rounding.large) / 64
            onMoved: v => root.apply({
                    radiusValue: Math.round(v * 64)
                })
        }

        SectionHeader {
            text: Tr.tr("Color")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.tints

                StyledRect {
                    id: colorOption

                    required property var modelData
                    readonly property bool chosen: (root.ap.cor ?? "") === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 44
                    radius: Tokens.rounding.full
                    color: chosen ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        onClicked: root.apply({
                                cor: colorOption.modelData.id
                            })
                    }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Rectangle {
                            implicitWidth: 14
                            implicitHeight: 14
                            radius: 7
                            color: colorOption.modelData.color
                            border.width: 1
                            border.color: Colours.palette.m3outline

                            Rectangle {
                                anchors.centerIn: parent
                                visible: colorOption.modelData.id === ""
                                width: 2
                                height: 16
                                rotation: 45
                                color: Colours.palette.m3onSurfaceVariant
                            }
                        }

                        StyledText {
                            text: colorOption.modelData.label
                            color: colorOption.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.label.small
                        }
                    }
                }
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.small
            visible: (root.ap.cor ?? "") !== ""
            first: true
            last: true
            label: Tr.tr("Color intensity")
            valueLabel: Math.round((root.ap.intensidade ?? 0.8) * 100) + "%"
            value: root.ap.intensidade ?? 0.8
            onMoved: v => root.apply({
                    intensidade: Math.round(v * 100) / 100
                })
        }

        SectionHeader {
            text: Tr.tr("More")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Shadow")
            checked: root.ap.sombra ?? false
            onToggled: root.apply({
                    sombra: checked
                })
        }

        ToggleRow {
            last: true
            text: Tr.tr("Invert light/dark")
            subtext: Tr.tr("Light widget on dark theme, dark on light")
            checked: root.ap.invertido ?? false
            onToggled: root.apply({
                    invertido: checked
                })
        }

        TextButton {
            Layout.topMargin: Tokens.spacing.large
            Layout.alignment: Qt.AlignHCenter
            text: Tr.tr("Reset appearance")
            type: TextButton.Text
            onClicked: {
                Widgets.setOption(root.id_, "aparencia", undefined);
            }
        }
    }

    component ToolAction: StyledRect {
        id: act

        property string icon
        property string label
        property bool danger
        property bool chosen

        signal activated

        Layout.fillWidth: true
        implicitHeight: 64
        radius: Tokens.rounding.large
        color: danger ? Colours.palette.m3errorContainer : chosen ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            color: act.danger ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSurface
            onClicked: act.activated()
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 2

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: act.icon
                color: act.danger ? Colours.palette.m3onErrorContainer : act.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                fill: act.chosen ? 1 : 0
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: act.label
                color: act.danger ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.small
            }
        }
    }
}
