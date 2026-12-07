pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    property int dragFrom: -1
    property int dragTo: -1
    property real dragDy: 0
    property real rowStep: 0
    property bool committing: false

    title: Tr.tr("Dock")
    isSubPage: true

    function appEntry(appId: string): var {
        return DesktopEntries.heuristicLookup(appId);
    }

    function removePinnedApp(index: int): void {
        const list = [...DockSettings.pinnedApps];
        list.splice(index, 1);
        DockSettings.pinnedApps = list;
    }

    function movePinnedApp(from: int, to: int): void {
        if (from === to || from < 0 || to < 0)
            return;
        const list = [...DockSettings.pinnedApps];
        const [item] = list.splice(from, 1);
        list.splice(to, 0, item);
        DockSettings.pinnedApps = list;
    }

    function rowOffset(index: int): real {
        if (dragFrom < 0)
            return 0;
        if (index === dragFrom)
            return dragDy;
        if (dragFrom < dragTo && index > dragFrom && index <= dragTo)
            return -rowStep;
        if (dragTo < dragFrom && index >= dragTo && index < dragFrom)
            return rowStep;
        return 0;
    }

    function addPinnedApp(appId: string): void {
        const list = [...DockSettings.pinnedApps];
        if (!list.includes(appId)) {
            list.push(appId);
            DockSettings.pinnedApps = list;
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent?.horizontalCenter
        anchors.top: parent?.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Enabled")
            subtext: Tr.tr("Shows the app dock at the bottom of the screen")
            checked: Features.on("dock")
            onToggled: Features.set("dock", checked)
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Show on hover")
            subtext: DockSettings.showOnHover ? Tr.tr("The dock appears on hover; the launcher opens on drag") : Tr.tr("The dock appears on drag; the launcher opens on hover")
            checked: DockSettings.showOnHover
            onToggled: {
                DockSettings.showOnHover = checked;
                GlobalConfig.launcher.showOnHover = !checked;
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Always visible")
            subtext: Tr.tr("Keeps the dock on screen and windows above it; hides in fullscreen")
            checked: DockSettings.pinned
            onToggled: DockSettings.pinned = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            enabled: !DockSettings.pinned
            opacity: enabled ? 1 : 0.5
            text: Tr.tr("Show on empty workspaces")
            subtext: Tr.tr("The dock stays open while the workspace has no windows")
            checked: DockSettings.showOnEmpty
            onToggled: DockSettings.showOnEmpty = checked
        }

        SectionHeader {
            text: Tr.tr("Behavior and size")
        }

        StepperRow {
            first: true
            Layout.fillWidth: true
            label: Tr.tr("Apps at full size")
            subtext: Tr.tr("With more apps than this the dock shrinks the icons")
            value: DockSettings.maxSlots
            from: 3
            to: 30
            stepSize: 1
            onMoved: v => DockSettings.maxSlots = Math.round(v)
        }

        StepperRow {
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("How many pixels to drag before the dock appears")
            value: DockSettings.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => DockSettings.dragThreshold = Math.round(v)
        }

        SectionHeader {
            text: Tr.tr("Icons")
        }

        ChipRow {
            first: true
            label: Tr.tr("Icon pack")
            values: IconThemes.themes.map(t => t.id)
            labels: IconThemes.themes.map(t => t.id.replace(/[-_]/g, " "))
            current: IconThemes.active
            onPicked: v => IconThemes.select(v)
        }

        ChipRow {
            enabled: IconThemes.hasVariants
            opacity: enabled ? 1 : 0.5
            label: Tr.tr("Variant")
            values: ["auto", "light", "dark"]
            labels: [Tr.tr("Auto"), Tr.tr("Light"), Tr.tr("Dark")]
            current: DockSettings.iconVariant
            onPicked: v => DockSettings.iconVariant = v
        }

        ConnectedRect {
            Layout.fillWidth: true
            implicitHeight: previewRow.implicitHeight + Tokens.padding.large * 2

            Row {
                id: previewRow

                anchors.centerIn: parent
                spacing: Tokens.spacing.medium

                Repeater {
                    model: ScriptModel {
                        values: DockSettings.pinnedApps.slice(0, 8)
                    }

                    TintedIcon {
                        required property string modelData

                        source: IconThemes.icon(root.appEntry(modelData)?.icon ?? "", "application-x-executable")
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 2.2)
                        tint: DockSettings.iconTint
                        colour: DockSettings.tintColour
                        saturation: DockSettings.iconSaturation
                    }
                }
            }
        }

        ChipRow {
            label: Tr.tr("Style")
            values: ["original", "gradient", "accent", "mono", "grey"]
            labels: [Tr.tr("Original"), Tr.tr("Gradient"), Tr.tr("Accent"), Tr.tr("Monochrome"), Tr.tr("Grayscale")]
            current: DockSettings.iconTint
            onPicked: v => DockSettings.iconTint = v
        }

        ChipRow {
            enabled: DockSettings.iconTint !== "original" && DockSettings.iconTint !== "grey"
            opacity: enabled ? 1 : 0.5
            label: Tr.tr("Color")
            values: ["primary", "secondary", "tertiary"]
            labels: [Tr.tr("Primary"), Tr.tr("Secondary"), Tr.tr("Tertiary")]
            current: DockSettings.iconColour
            onPicked: v => DockSettings.iconColour = v
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Fill the tile")
            subtext: Tr.tr("The icon takes the whole square instead of sitting on a background")
            checked: DockSettings.iconFill
            onToggled: DockSettings.iconFill = checked
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            text: Tr.tr("Use everywhere")
            subtext: Tr.tr("Pack and style also apply to the launcher, overview, popouts and notifications")
            checked: DockSettings.iconsEverywhere
            onToggled: DockSettings.iconsEverywhere = checked
        }

        SectionHeader {
            text: Tr.tr("Pinned apps — drag ⠿ to reorder")
        }

        Repeater {
            model: ScriptModel {
                values: [...DockSettings.pinnedApps]
            }

            ConnectedRect {
                id: pinnedRow

                required property string modelData
                required property int index

                Layout.fillWidth: true
                first: index === 0
                last: false
                implicitHeight: rowLayout.implicitHeight + Tokens.padding.medium * 2
                z: root.dragFrom === index ? 10 : 0
                opacity: root.dragFrom === index ? 0.9 : 1

                transform: Translate {
                    y: root.rowOffset(pinnedRow.index)

                    Behavior on y {
                        enabled: !root.committing && root.dragFrom !== pinnedRow.index
                        Anim {}
                    }
                }

                RowLayout {
                    id: rowLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.medium
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "drag_indicator"
                        color: dragArea.pressed ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant

                        MouseArea {
                            id: dragArea

                            property real startY

                            anchors.fill: parent
                            anchors.margins: -Tokens.padding.small
                            preventStealing: true
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                            onPressed: mouse => {
                                startY = mapToItem(root, 0, mouse.y).y;
                                root.rowStep = pinnedRow.height + Tokens.spacing.extraSmall / 2;
                                root.dragDy = 0;
                                root.dragTo = pinnedRow.index;
                                root.dragFrom = pinnedRow.index;
                            }
                            onPositionChanged: mouse => {
                                if (root.dragFrom < 0)
                                    return;
                                const dy = mapToItem(root, 0, mouse.y).y - startY;
                                root.dragDy = dy;
                                const last = DockSettings.pinnedApps.length - 1;
                                root.dragTo = Math.max(0, Math.min(last, pinnedRow.index + Math.round(dy / root.rowStep)));
                            }
                            onReleased: {
                                const from = root.dragFrom;
                                const to = root.dragTo;
                                root.committing = true;
                                root.dragFrom = -1;
                                root.dragTo = -1;
                                root.dragDy = 0;
                                root.movePinnedApp(from, to);
                                Qt.callLater(() => root.committing = false);
                            }
                            onCanceled: {
                                root.dragFrom = -1;
                                root.dragTo = -1;
                                root.dragDy = 0;
                            }
                        }
                    }

                    TintedIcon {
                        tint: DockSettings.iconTint
                        colour: DockSettings.tintColour
                        saturation: DockSettings.iconSaturation
                        source: IconThemes.icon(root.appEntry(pinnedRow.modelData)?.icon ?? "", "application-x-executable")
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: root.appEntry(pinnedRow.modelData)?.name ?? pinnedRow.modelData
                        font: Tokens.font.body.small
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: root.removePinnedApp(pinnedRow.index)
                    }
                }
            }
        }

        DialogSelectButton {
            Layout.fillWidth: true

            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Pin an app")
            header: Tr.tr("Choose the app to pin")
            acceptLabel: Tr.tr("Pin")

            model: [...DesktopEntries.applications.values].filter(a => a.id && a.name && !DockSettings.pinnedApps.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name)).map(a => ({
                        id: a.id,
                        label: a.name
                    }))

            onAccepted: {
                if (selectedItem)
                    root.addPinnedApp(selectedItem);
            }
        }
    }
}
