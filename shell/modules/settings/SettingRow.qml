pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    required property var entry
    property bool divider: true
    property var store: null
    // Card look for the settings grid: leading icon, own background, bools toggle on click.
    property bool tile

    readonly property string sid: entry.id ?? entry.key
    readonly property var value: store ? store.get(entry) : Settings.get(sid)
    readonly property bool available: store ? store.available(entry) : Settings.available(sid)
    readonly property bool atDefault: store ? store.isDefault(entry) : Settings.isDefault(sid)
    readonly property bool numeric: entry.type === "int" || entry.type === "real"
    readonly property bool lit: SettingsUi.highlight === sid
    readonly property real span: (entry.max ?? 1) - (entry.min ?? 0)
    readonly property var choices: entry.type === "choice" ? entry.options ?? [] : []
    readonly property bool swatches: choices.some(o => o.value !== "" && o.value !== "custom") && choices.every(o => typeof o.value === "string" && (o.value === "" || o.value === "custom" || Colours.palette[`m3${o.value}`] !== undefined))
    readonly property bool iconic: choices.length > 0 && choices.every(o => !!o.icon)
    readonly property bool sliding: !tile && !swatches && !iconic && choices.length > 5
    readonly property bool isBool: entry.type === "bool"
    readonly property bool lit2: tile && isBool && !!value
    readonly property string icon: entry.icon ?? ({
            bool: "toggle_on",
            int: "tune",
            real: "tune",
            choice: "list",
            color: "palette",
            text: "edit",
            list: "list"
        })[entry.type] ?? "tune"

    property bool picking

    signal focusMe(item: Item)

    Timer {
        id: pending

        property string colour

        interval: 150
        onTriggered: root.write(colour)
    }

    function write(v: var): void {
        if (store)
            store.set(entry, v);
        else
            Settings.set(sid, v);
    }

    function format(v: real): string {
        return SettingsUi.format(entry, v);
    }

    function fraction(v: real): real {
        return span > 0 ? (v - (entry.min ?? 0)) / span : 0;
    }

    function fromFraction(f: real): real {
        const step = entry.step ?? (entry.type === "int" ? 1 : 0.01);
        const raw = (entry.min ?? 0) + f * span;
        return Math.round(raw / step) * step;
    }

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2
    opacity: available ? 1 : 0.4
    enabled: available

    function flash(): void {
        focusMe(root);
        pulse.restart();
    }

    onLitChanged: if (lit)
        flash()
    Component.onCompleted: if (lit)
        Qt.callLater(flash)

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    StyledRect {
        id: card

        visible: root.tile
        anchors.fill: parent
        radius: Tokens.rounding.large
        color: root.lit2 ? Qt.alpha(Colours.palette.m3secondaryContainer, 0.6) : Colours.tPalette.m3surfaceContainerHigh
        border.width: root.lit2 ? 0 : 1
        border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            visible: root.isBool
            radius: card.radius
            color: Colours.palette.m3onSurface
            onClicked: root.write(!root.value)
        }
    }

    StyledRect {
        id: glow

        anchors.fill: parent
        anchors.margins: root.tile ? 0 : Tokens.padding.extraSmall
        radius: Tokens.rounding.large
        color: Colours.palette.m3primary
        opacity: 0
    }

    SequentialAnimation {
        id: pulse

        loops: 2

        Anim {
            target: glow
            property: "opacity"
            to: 0.22
            type: Anim.DefaultEffects
        }
        Anim {
            target: glow
            property: "opacity"
            to: 0
            type: Anim.SlowEffects
        }
    }

    StyledRect {
        visible: root.divider && !root.tile
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        implicitHeight: 1
        color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)
    }

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.tile ? Tokens.padding.large : Tokens.padding.largeIncreased
        anchors.rightMargin: root.tile ? Tokens.padding.large : Tokens.padding.largeIncreased
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            StyledRect {
                visible: root.tile
                Layout.alignment: Qt.AlignTop
                implicitWidth: 40
                implicitHeight: 40
                radius: root.lit2 ? Tokens.rounding.full : Tokens.rounding.medium
                color: root.lit2 ? Colours.palette.m3primary : root.isBool ? Colours.tPalette.m3surfaceContainerHighest : Colours.palette.m3secondaryContainer

                Behavior on radius {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                Behavior on color {
                    CAnim {}
                }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.icon
                    fill: root.lit2 ? 1 : 0
                    fontStyle: Tokens.font.icon.medium
                    color: root.lit2 ? Colours.palette.m3onPrimary : root.isBool ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3onSecondaryContainer
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr(root.entry.label)
                    font: Tokens.font.body.medium
                    wrapMode: Text.WordWrap
                }

                StyledText {
                    Layout.fillWidth: true
                    visible: !!root.entry.description
                    text: root.entry.description ? Tr.tr(root.entry.description) : ""
                    font: Tokens.font.body.small
                    color: Colours.palette.m3onSurfaceVariant
                    wrapMode: Text.WordWrap
                    maximumLineCount: root.tile ? 2 : 100
                    elide: Text.ElideRight
                }
            }

            IconButton {
                visible: !root.atDefault && root.entry.default !== undefined
                icon: "restart_alt"
                type: IconButton.Text
                font: Tokens.font.icon.small
                onClicked: root.store ? root.store.reset(root.entry) : Settings.reset(root.sid)
            }

            StyledText {
                visible: root.swatches
                text: Tr.tr(root.choices.find(o => o.value === (root.value ?? ""))?.label ?? "")
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }

            StyledText {
                visible: root.numeric
                text: root.format(slider.pressed ? root.fromFraction(slider.value) : root.value)
                font: Tokens.font.label.large
                color: Colours.palette.m3primary
            }

            StyledRect {
                visible: root.entry.type === "color"
                implicitWidth: 36
                implicitHeight: 36
                radius: Tokens.rounding.full
                color: root.entry.type === "color" ? root.value : "transparent"
                border.width: root.picking ? 3 : 1
                border.color: root.picking ? Colours.palette.m3primary : Colours.palette.m3outlineVariant

                StateLayer {
                    radius: parent.radius
                    color: Colours.palette.m3onSurface
                    onClicked: root.picking = !root.picking
                }
            }

            StyledSwitch {
                visible: root.entry.type === "bool"
                checked: !!root.value
                onToggled: root.write(checked)
            }
        }

        StyledTextField {
            id: textField

            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.entry.type === "text"
            text: root.entry.type === "text" ? String(root.value ?? "") : ""
            placeholderText: root.entry.placeholder ?? ""
            echoMode: root.entry.secret ? TextInput.Password : TextInput.Normal
            onEditingFinished: if (root.entry.type === "text" && text !== String(root.value ?? ""))
                root.write(text)
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.entry.type === "list"
            spacing: Tokens.spacing.small

            Repeater {
                model: root.entry.type === "list" ? (root.value ?? []) : []

                StyledRect {
                    id: item

                    required property var modelData
                    required property int index

                    implicitWidth: itemRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: 32
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3secondaryContainer

                    Row {
                        id: itemRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: String(item.modelData)
                            font: Tokens.font.label.large
                            color: Colours.palette.m3onSecondaryContainer
                        }

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "close"
                            fontStyle: Tokens.font.icon.small
                            color: Colours.palette.m3onSecondaryContainer

                            StateLayer {
                                anchors.margins: -4
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3onSecondaryContainer
                                onClicked: root.write((root.value ?? []).filter((_, i) => i !== item.index))
                            }
                        }
                    }
                }
            }

            StyledTextField {
                implicitWidth: 180
                placeholderText: Tr.tr("Add")
                onAccepted: {
                    const v = text.trim();
                    if (v !== "" && !(root.value ?? []).includes(v))
                        root.write((root.value ?? []).concat([v]));
                    text = "";
                }
            }
        }

        StyledSlider {
            id: slider

            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.numeric
            implicitHeight: Tokens.padding.medium * 2
            radius: Tokens.rounding.small
            value: root.numeric ? root.fraction(root.value) : 0
            origin: root.numeric && (root.entry.min ?? 0) < 0 && (root.entry.max ?? 1) > 0 ? root.fraction(0) : -1
            onReleased: v => root.write(root.fromFraction(v))
        }

        Loader {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            active: root.entry.type === "color" && root.picking && root.available
            visible: active

            sourceComponent: ColourPicker {
                value: root.value
                onPicked: c => {
                    pending.colour = c.toString();
                    pending.restart();
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.tile && root.iconic
            spacing: Tokens.spacing.small
            uniformCellSizes: true

            Repeater {
                model: root.tile && root.iconic ? root.choices : []

                StyledRect {
                    id: bigChoice

                    required property var modelData
                    readonly property bool chosen: root.value === modelData.value

                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: chosen ? Tokens.rounding.large : Tokens.rounding.medium
                    color: chosen ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHighest

                    Behavior on radius {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }

                    Behavior on color {
                        CAnim {}
                    }

                    StateLayer {
                        radius: bigChoice.radius
                        color: bigChoice.chosen ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                        onClicked: root.write(bigChoice.modelData.value)
                    }

                    Column {
                        anchors.centerIn: parent
                        width: parent.width - Tokens.padding.small * 2
                        spacing: 2

                        MaterialIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: bigChoice.modelData.icon
                            fill: bigChoice.chosen ? 1 : 0
                            fontStyle: Tokens.font.icon.large
                            color: bigChoice.chosen ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: Tr.tr(bigChoice.modelData.label)
                            font: Tokens.font.label.medium
                            elide: Text.ElideRight
                            color: bigChoice.chosen ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                        }
                    }
                }
            }
        }

        StyledRect {
            Layout.topMargin: Tokens.spacing.small
            visible: root.iconic && !root.tile
            implicitWidth: iconRow.implicitWidth + 8
            implicitHeight: iconRow.implicitHeight + 8
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHighest

            Row {
                id: iconRow

                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: root.iconic && !root.tile ? root.choices : []

                    StyledRect {
                        id: iconChoice

                        required property var modelData
                        readonly property bool chosen: root.value === modelData.value

                        implicitWidth: 38
                        implicitHeight: 32
                        radius: Tokens.rounding.full
                        color: chosen ? Colours.palette.m3secondaryContainer : "transparent"

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: iconChoice.modelData.icon
                            color: iconChoice.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.small
                        }

                        StateLayer {
                            radius: iconChoice.radius
                            onClicked: root.write(iconChoice.modelData.value)
                        }
                    }
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.choices.length > 0 && !root.swatches && !root.sliding && !root.iconic
            spacing: Tokens.spacing.small

            Repeater {
                model: !root.swatches && !root.sliding && !root.iconic ? root.choices : []

                ChoiceChip {
                    required property var modelData

                    text: Tr.tr(modelData.label)
                    selected: root.value === modelData.value
                    onClicked: root.write(modelData.value)
                }
            }
        }

        Flickable {
            id: slide

            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.sliding
            implicitHeight: slideRow.implicitHeight
            contentWidth: slideRow.implicitWidth
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            function reveal(): void {
                const chip = slideRepeater.itemAt(root.choices.findIndex(o => o.value === root.value));
                if (chip && width > 0)
                    contentX = Math.max(0, Math.min(contentWidth - width, chip.x - (width - chip.width) / 2));
            }

            onWidthChanged: reveal()
            Component.onCompleted: Qt.callLater(reveal)

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    const d = event.angleDelta.x !== 0 ? event.angleDelta.x : event.angleDelta.y;
                    slide.contentX = Math.max(0, Math.min(slide.contentWidth - slide.width, slide.contentX - d));
                }
            }

            Row {
                id: slideRow

                spacing: Tokens.spacing.small

                Repeater {
                    id: slideRepeater

                    model: root.sliding ? root.choices : []

                    ChoiceChip {
                        required property var modelData

                        text: Tr.tr(modelData.label)
                        selected: root.value === modelData.value
                        onClicked: root.write(modelData.value)
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.swatches
            spacing: Tokens.spacing.small

            Repeater {
                model: root.swatches ? root.choices : []

                StyledRect {
                    id: swatch

                    required property var modelData
                    readonly property bool chosen: (root.value ?? "") === modelData.value
                    readonly property bool special: modelData.value === "" || modelData.value === "custom"

                    implicitWidth: 28
                    implicitHeight: 28
                    radius: Tokens.rounding.full
                    color: special ? Colours.palette.m3surfaceContainerHighest : Colours.palette[`m3${modelData.value}`]
                    border.width: chosen ? 3 : 1
                    border.color: chosen ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant

                    MaterialIcon {
                        anchors.centerIn: parent
                        visible: swatch.chosen || swatch.special
                        text: swatch.special && !swatch.chosen ? (swatch.modelData.value === "" ? "auto_awesome" : "colorize") : "check"
                        color: swatch.special ? Colours.palette.m3onSurface : Colours.palette.m3surface
                        fontStyle: Tokens.font.icon.small
                    }

                    StateLayer {
                        radius: swatch.radius
                        onClicked: root.write(swatch.modelData.value)
                    }
                }
            }

        }
    }
}
