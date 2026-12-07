pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    readonly property var known: ({
            logo: ["brightness_3", Tr.tr("Logo")],
            workspaces: ["more_horiz", Tr.tr("Workspaces")],
            activeWindow: ["web_asset", Tr.tr("Active window")],
            spotify: ["music_note", Tr.tr("Media")],
            github: ["commit", Tr.tr("GitHub")],
            clock: ["schedule", Tr.tr("Clock")],
            statusIcons: ["toggle_on", Tr.tr("Status icons")],
            tray: ["apps", Tr.tr("System tray")],
            dock: ["dock_to_bottom", Tr.tr("Dock")],
            power: ["power_settings_new", Tr.tr("Power menu")],
            spacer: ["space_bar", Tr.tr("Spacer")]
        })
    readonly property bool horizontal: GlobalConfig.bar.position === "top" || GlobalConfig.bar.position === "bottom"
    readonly property var zones: [
        {
            key: "start",
            label: horizontal ? Tr.tr("Left") : Tr.tr("Top")
        },
        {
            key: "center",
            label: Tr.tr("Center")
        },
        {
            key: "end",
            label: horizontal ? Tr.tr("Right") : Tr.tr("Bottom")
        }
    ]

    property string adding
    property var drag: null
    property var drop: null
    property point dragPos

    function list(zone: string): var {
        return GlobalConfig.bar.entries[zone];
    }

    function shown(zone: string): var {
        return list(zone).values.map((e, i) => ({
                    id: e.id,
                    enabled: e.enabled,
                    index: i
                })).filter(e => e.enabled && root.known[e.id] && Features.slotOn("bar", e.id));
    }

    function used(id: string): bool {
        return ["start", "center", "end"].some(z => list(z).values.some(e => e.id === id && e.enabled));
    }

    function free(): var {
        return Object.keys(known).filter(id => (id === "spacer" || !used(id)) && Features.slotOn("bar", id));
    }

    function add(zone: string, id: string): void {
        const l = list(zone);
        const hidden = l.values.findIndex(e => e.id === id && !e.enabled);
        if (hidden >= 0)
            l.at(hidden).enabled = true;
        else
            l.insert({
                id,
                enabled: true
            });
        adding = "";
        GlobalConfig.save();
    }

    function removeAt(zone: string, index: int): void {
        if (Editor.barItem === `${zone}:${index}`)
            Editor.barItem = "";
        list(zone).remove(index);
        GlobalConfig.save();
    }

    function place(fromZone: string, fromIndex: int, toZone: string, slot: int): void {
        const target = shown(toZone);
        if (fromZone === toZone) {
            const at = slot < target.length ? target[slot].index : list(toZone).count;
            const to = at > fromIndex ? at - 1 : at;
            if (to !== fromIndex)
                list(toZone).move(fromIndex, Math.min(to, list(toZone).count - 1));
        } else {
            const id = list(fromZone).values[fromIndex].id;
            list(fromZone).remove(fromIndex);
            const at = slot < target.length ? target[slot].index : list(toZone).count;
            list(toZone).insert({
                id,
                enabled: true
            }, at);
        }
        Editor.barItem = "";
        GlobalConfig.save();
    }

    function locate(p: point): var {
        for (let z = 0; z < zoneRepeater.count; z++) {
            const box = zoneRepeater.itemAt(z);
            if (!box)
                continue;
            const local = root.mapToItem(box.flow, p.x, p.y);
            if (local.x < -12 || local.y < -12 || local.x > box.flow.width + 12 || local.y > box.flow.height + 12)
                continue;
            let slot = box.chips.count;
            for (let i = 0; i < box.chips.count; i++) {
                const c = box.chips.itemAt(i);
                if (!c)
                    continue;
                const sameLine = local.y >= c.y && local.y <= c.y + c.height;
                if ((sameLine && local.x < c.x + c.width / 2) || local.y < c.y) {
                    slot = i;
                    break;
                }
            }
            return {
                zone: box.zone,
                slot
            };
        }
        return null;
    }

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column

        width: root.width
        spacing: Tokens.spacing.medium

    Repeater {
        id: zoneRepeater

        model: root.zones

        ColumnLayout {
            id: zoneBox

            required property var modelData
            readonly property string zone: modelData.key
            readonly property var items: root.shown(zone)
            readonly property alias flow: flow
            readonly property alias chips: chips

            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            StyledText {
                Layout.leftMargin: Tokens.padding.small
                text: zoneBox.modelData.label
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }

            StyledRect {
                Layout.fillWidth: true
                implicitHeight: flow.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainerHigh
                border.width: root.drop?.zone === zoneBox.zone ? 2 : 0
                border.color: Colours.palette.m3primary

                Flow {
                    id: flow

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Tokens.padding.small
                    spacing: Tokens.spacing.small

                    Repeater {
                        id: chips

                        model: zoneBox.items

                        StyledRect {
                            id: chip

                            required property var modelData
                            required property int index
                            readonly property string key: `${zoneBox.zone}:${modelData.index}`
                            readonly property bool chosen: Editor.barItem === key
                            readonly property bool lifted: root.drag?.key === key

                            implicitHeight: 36
                            implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
                            radius: Tokens.rounding.medium
                            color: chosen ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHighest
                            opacity: lifted ? 0.35 : 1

                            StyledRect {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: -Tokens.spacing.small / 2 - 1
                                width: 2
                                radius: 1
                                visible: !!root.drop && root.drop.zone === zoneBox.zone && root.drop.slot === chip.index
                                color: Colours.palette.m3primary
                            }

                            StateLayer {
                                radius: chip.radius
                                onClicked: Editor.barItem = chip.chosen ? "" : chip.key

                                DragHandler {
                                    target: null
                                    dragThreshold: 6
                                    onActiveChanged: {
                                        if (active) {
                                            root.drag = {
                                                key: chip.key,
                                                zone: zoneBox.zone,
                                                index: chip.modelData.index,
                                                id: chip.modelData.id
                                            };
                                        } else if (root.drag) {
                                            const d = root.drag;
                                            const target = root.drop;
                                            root.drag = null;
                                            root.drop = null;
                                            if (target)
                                                root.place(d.zone, d.index, target.zone, target.slot);
                                        }
                                    }
                                    onCentroidChanged: {
                                        if (!active)
                                            return;
                                        root.dragPos = chip.mapToItem(root, centroid.position.x, centroid.position.y);
                                        root.drop = root.locate(root.dragPos);
                                    }
                                }
                            }

                            RowLayout {
                                id: chipRow

                                anchors.centerIn: parent
                                spacing: Tokens.spacing.small

                                MaterialIcon {
                                    text: root.known[chip.modelData.id]?.[0] ?? "widgets"
                                    color: chip.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3primary
                                    fontStyle: Tokens.font.icon.small
                                }

                                StyledText {
                                    text: root.known[chip.modelData.id]?.[1] ?? chip.modelData.id
                                    color: chip.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                    font: Tokens.font.label.large
                                }

                                MaterialIcon {
                                    text: "close"
                                    color: Colours.palette.m3onSurfaceVariant
                                    fontStyle: Tokens.font.icon.small

                                    StateLayer {
                                        anchors.margins: -4
                                        radius: Tokens.rounding.full
                                        onClicked: root.removeAt(zoneBox.zone, chip.modelData.index)
                                    }
                                }
                            }
                        }
                    }

                    StyledRect {
                        implicitHeight: 36
                        implicitWidth: 36
                        radius: Tokens.rounding.medium
                        color: root.adding === zoneBox.zone ? Colours.palette.m3secondaryContainer : "transparent"
                        border.width: 1
                        border.color: Colours.palette.m3outlineVariant

                        StateLayer {
                            radius: parent.radius
                            onClicked: root.adding = root.adding === zoneBox.zone ? "" : zoneBox.zone
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: "add"
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }
                }
            }

            Flow {
                Layout.fillWidth: true
                visible: root.adding === zoneBox.zone
                spacing: Tokens.spacing.small

                Repeater {
                    model: root.adding === zoneBox.zone ? root.free() : []

                    StyledRect {
                        id: option

                        required property string modelData

                        implicitHeight: 34
                        implicitWidth: optionRow.implicitWidth + Tokens.padding.medium * 2
                        radius: Tokens.rounding.medium
                        color: "transparent"
                        border.width: 1
                        border.color: Colours.palette.m3outlineVariant

                        StateLayer {
                            radius: option.radius
                            onClicked: root.add(zoneBox.zone, option.modelData)
                        }

                        RowLayout {
                            id: optionRow

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                text: "add"
                                color: Colours.palette.m3primary
                                fontStyle: Tokens.font.icon.small
                            }

                            StyledText {
                                text: root.known[option.modelData][1]
                                font: Tokens.font.label.large
                            }
                        }
                    }
                }
            }
        }
    }

    }

    StyledRect {
        visible: !!root.drag
        x: root.dragPos.x - width / 2
        y: root.dragPos.y - height / 2
        z: 10
        implicitHeight: 36
        implicitWidth: ghostRow.implicitWidth + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        color: Colours.palette.m3primaryContainer

        RowLayout {
            id: ghostRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            MaterialIcon {
                text: root.known[root.drag?.id ?? ""]?.[0] ?? "widgets"
                color: Colours.palette.m3onPrimaryContainer
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                text: root.known[root.drag?.id ?? ""]?.[1] ?? ""
                color: Colours.palette.m3onPrimaryContainer
                font: Tokens.font.label.large
            }
        }
    }
}
