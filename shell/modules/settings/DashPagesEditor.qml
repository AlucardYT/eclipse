pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    property string selected
    property int capturing: -1
    property string notice
    property var binds: []

    readonly property int selectedPage: selected ? DashPanels.pageOf(selected) : -2
    readonly property var unused: DashPanels.registry.filter(p => !DashPanels.used.includes(p.id))

    function comboOf(event: var): string {
        const mods = [];
        if (event.modifiers & Qt.MetaModifier)
            mods.push("SUPER");
        if (event.modifiers & Qt.ControlModifier)
            mods.push("CTRL");
        if (event.modifiers & Qt.AltModifier)
            mods.push("ALT");
        if (event.modifiers & Qt.ShiftModifier)
            mods.push("SHIFT");
        const k = event.key;
        let name = "";
        if (k >= Qt.Key_F1 && k <= Qt.Key_F24)
            name = `F${k - Qt.Key_F1 + 1}`;
        else if ((k >= Qt.Key_A && k <= Qt.Key_Z) || (k >= Qt.Key_0 && k <= Qt.Key_9))
            name = String.fromCharCode(k);
        else
            name = {
                [Qt.Key_Space]: "space",
                [Qt.Key_Tab]: "Tab",
                [Qt.Key_Return]: "Return",
                [Qt.Key_Comma]: "comma",
                [Qt.Key_Period]: "period",
                [Qt.Key_Minus]: "minus",
                [Qt.Key_Equal]: "equal",
                [Qt.Key_Semicolon]: "semicolon",
                [Qt.Key_Slash]: "slash",
                [Qt.Key_Up]: "up",
                [Qt.Key_Down]: "down",
                [Qt.Key_Left]: "left",
                [Qt.Key_Right]: "right",
                [Qt.Key_Home]: "Home",
                [Qt.Key_End]: "End",
                [Qt.Key_Insert]: "Insert",
                [Qt.Key_Pause]: "Pause"
            }[k] ?? "";
        if (!name || mods.length === 0)
            return "";
        return mods.concat([name]).join(" + ");
    }

    function maskOf(combo: string): int {
        const bits = {
            SHIFT: 1,
            CTRL: 4,
            ALT: 8,
            SUPER: 64
        };
        return combo.split("+").map(s => s.trim()).reduce((m, s) => m | (bits[s] ?? 0), 0);
    }

    function keyOf(combo: string): string {
        return combo.split("+").pop().trim().toLowerCase();
    }

    function conflict(combo: string, page: int): string {
        const other = DashPanels.keys.findIndex((k, i) => i !== page && k && maskOf(k) === maskOf(combo) && keyOf(k) === keyOf(combo));
        if (other >= 0)
            return Tr.tr("Page %1").arg(other + 1);
        if (DashPanels.keys.some(k => k && maskOf(k) === maskOf(combo) && keyOf(k) === keyOf(combo)))
            return "";
        const hit = binds.find(b => !b.submap && b.modmask === maskOf(combo) && String(b.key).toLowerCase() === keyOf(combo));
        return hit ? (hit.description || Tr.tr("another shortcut")) : "";
    }

    function capture(page: int): void {
        notice = "";
        capturing = page;
        bindsProc.running = true;
        catcher.forceActiveFocus();
    }

    spacing: Tokens.spacing.medium

    Process {
        id: bindsProc

        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.binds = JSON.parse(text);
                } catch (e) {
                    root.binds = [];
                }
            }
        }
    }

    Item {
        id: catcher

        focus: root.capturing >= 0
        Keys.onPressed: event => {
            event.accepted = true;
            if (event.key === Qt.Key_Escape) {
                root.capturing = -1;
                return;
            }
            if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                DashPanels.setKey(root.capturing, "");
                root.capturing = -1;
                return;
            }
            const combo = root.comboOf(event);
            if (!combo)
                return;
            const clash = root.conflict(combo, root.capturing);
            if (clash) {
                root.notice = Tr.tr("%1 is already used by: %2").arg(combo).arg(clash);
                return;
            }
            DashPanels.setKey(root.capturing, combo);
            root.capturing = -1;
            root.notice = "";
        }
        onActiveFocusChanged: if (!activeFocus)
            root.capturing = -1
    }

    StyledText {
        Layout.fillWidth: true
        text: Tr.tr("Up to %1 panels per page. A page with one panel opens alone, without tabs.").arg(DashPanels.maxPerPage)
        font: Tokens.font.body.small
        color: Colours.palette.m3onSurfaceVariant
        wrapMode: Text.WordWrap
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        StyledText {
            text: Tr.tr("On hover")
            font: Tokens.font.body.medium
        }

        Item {
            Layout.fillWidth: true
        }

        ChoiceChip {
            text: Tr.tr("Off")
            selected: !Config.dashboard.showOnHover
            onClicked: DashPanels.setHover(-1)
        }

        Repeater {
            model: DashPanels.pages.length

            ChoiceChip {
                required property int index

                text: Tr.tr("Page %1").arg(index + 1)
                selected: Config.dashboard.showOnHover && DashPanels.hoverPage === index
                onClicked: DashPanels.setHover(index)
            }
        }
    }

    Repeater {
        model: DashPanels.pages

        StyledRect {
            id: pageCard

            required property var modelData
            required property int index

            Layout.fillWidth: true
            implicitHeight: pageCol.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.large
            color: Colours.tPalette.m3surfaceContainerHigh

            ColumnLayout {
                id: pageCol

                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: Tr.tr("Page %1").arg(pageCard.index + 1)
                        font: Tokens.font.title.small
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: `${pageCard.modelData.length}/${DashPanels.maxPerPage}`
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3outline
                    }

                    StyledRect {
                        implicitWidth: keyText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: 32
                        radius: Tokens.rounding.full
                        color: root.capturing === pageCard.index ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHighest

                        StateLayer {
                            radius: parent.radius
                            color: Colours.palette.m3onSurface
                            onClicked: root.capturing === pageCard.index ? root.capturing = -1 : root.capture(pageCard.index)
                        }

                        StyledText {
                            id: keyText

                            anchors.centerIn: parent
                            text: root.capturing === pageCard.index ? Tr.tr("Press the keys…") : (DashPanels.keys[pageCard.index] || Tr.tr("No shortcut"))
                            font: Tokens.font.label.large
                            color: root.capturing === pageCard.index ? Colours.palette.m3onPrimary : DashPanels.keys[pageCard.index] ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                        }
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: pageCard.modelData

                        PanelChip {
                            required property string modelData

                            panel: modelData
                        }
                    }
                }

                Actions {
                    visible: root.selectedPage === pageCard.index
                    page: pageCard.index
                }
            }
        }
    }

    StyledRect {
        Layout.fillWidth: true
        visible: root.unused.length > 0
        implicitHeight: outCol.implicitHeight + Tokens.padding.large * 2
        radius: Tokens.rounding.large
        color: "transparent"
        border.width: 1
        border.color: Colours.palette.m3outlineVariant

        ColumnLayout {
            id: outCol

            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.medium

            StyledText {
                text: Tr.tr("Not in the panel")
                font: Tokens.font.title.small
                color: Colours.palette.m3onSurfaceVariant
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: root.unused

                    PanelChip {
                        required property var modelData

                        panel: modelData.id
                    }
                }
            }

            Actions {
                visible: root.selectedPage === -1
                page: -1
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        visible: !!root.notice
        text: root.notice
        font: Tokens.font.body.small
        color: Colours.palette.m3error
        wrapMode: Text.WordWrap
    }

    component PanelChip: StyledRect {
        id: chip

        required property string panel
        readonly property var info: DashPanels.byId[panel]
        readonly property bool isSelected: root.selected === panel

        implicitWidth: chipRow.implicitWidth + Tokens.padding.large * 2
        implicitHeight: 36
        radius: Tokens.rounding.full
        color: isSelected ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer

        StateLayer {
            radius: parent.radius
            color: chip.isSelected ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
            onClicked: root.selected = chip.isSelected ? "" : chip.panel
        }

        RowLayout {
            id: chipRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: chip.info?.icon ?? ""
                fontStyle: Tokens.font.icon.small
                color: chip.isSelected ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
            }

            StyledText {
                text: chip.info?.label ?? chip.panel
                font: Tokens.font.label.large
                color: chip.isSelected ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
            }
        }
    }

    component Actions: Flow {
        id: actions

        required property int page

        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        ActionChip {
            visible: actions.page >= 0
            icon: "chevron_left"
            text: Tr.tr("Before")
            onClicked: DashPanels.shift(root.selected, -1)
        }

        ActionChip {
            visible: actions.page >= 0
            icon: "chevron_right"
            text: Tr.tr("After")
            onClicked: DashPanels.shift(root.selected, 1)
        }

        Repeater {
            model: DashPanels.pages.length

            ActionChip {
                required property int index

                visible: index !== actions.page
                enabled: DashPanels.pages[index].length < DashPanels.maxPerPage
                icon: "arrow_forward"
                text: Tr.tr("To page %1").arg(index + 1)
                onClicked: DashPanels.move(root.selected, index)
            }
        }

        ActionChip {
            visible: DashPanels.pages.length < DashPanels.maxPages && !(actions.page >= 0 && DashPanels.pages[actions.page].length === 1)
            icon: "add"
            text: Tr.tr("New page")
            onClicked: DashPanels.move(root.selected, DashPanels.pages.length)
        }

        ActionChip {
            visible: actions.page >= 0 && DashPanels.used.length > 1
            icon: "remove"
            text: Tr.tr("Take out")
            onClicked: {
                DashPanels.move(root.selected, -1);
                root.selected = "";
            }
        }
    }

    component ActionChip: StyledRect {
        id: action

        property string icon
        property string text

        signal clicked

        implicitWidth: actionRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 32
        radius: Tokens.rounding.full
        color: "transparent"
        border.width: 1
        border.color: Colours.palette.m3outlineVariant
        opacity: enabled ? 1 : 0.4

        StateLayer {
            radius: parent.radius
            color: Colours.palette.m3onSurface
            onClicked: action.clicked()
        }

        RowLayout {
            id: actionRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                text: action.icon
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                text: action.text
                font: Tokens.font.label.large
            }
        }
    }
}
