pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.modules.launcher.services
import qs.services
import QtQml.Models
import qs.i18n

Item {
    id: root

    required property ScreenState screenState
    required property var panels

    readonly property string edge: ShellExtras.dockEdge
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property int padding: Tokens.padding.large
    readonly property int rounding: Tokens.rounding.extraLarge
    readonly property int baseItemSize: Tokens.sizes.launcher.itemHeight * 1.2
    readonly property int itemCount: DockSettings.pinnedApps.length + runningOnlyApps.length + ((!hasContent || editMode) ? 1 : 0)
    readonly property real shrinkFactor: {
        const n = Math.max(1, itemCount);
        const bySlots = Math.max(1, DockSettings.maxSlots) / n;
        const screenW = root.vertical ? (QsWindow.window?.screen?.height ?? 1080) : (QsWindow.window?.screen?.width ?? 1920);
        const byScreen = (screenW * 0.85 - padding * 2) / (n * baseItemSize * 1.15);
        return Math.max(0.55, Math.min(1, bySlots, byScreen));
    }
    property real itemSize: Math.round(baseItemSize * shrinkFactor)
    readonly property int iconSize: itemSize * (DockSettings.iconFill ? 1 : 0.7)
    readonly property real itemSpacing: Math.max(Tokens.spacing.small, Tokens.spacing.medium * shrinkFactor)

    property bool editMode: false
    readonly property bool contextMenuOpen: contextMenu.expanded
    readonly property real contextMenuHeight: contextMenu.expanded ? contextMenu.menuHeight + padding * 2 : 0
    readonly property rect contextMenuRect: contextMenu.expanded ? contextMenu.menuRect : Qt.rect(0, 0, 0, 0)

    property var updateMenuContext: null

    readonly property var toplevelsByEntryId: {
        const toplevels = Hypr.toplevels.values;
        const map = {};
        for (const t of toplevels) {
            const cls = t.lastIpcObject?.class;
            if (!cls) continue;
            const entry = DesktopEntries.heuristicLookup(cls);
            const entryId = entry?.id;
            if (!entryId) continue;
            if (!map[entryId]) map[entryId] = [];
            map[entryId].push(t);
        }
        return map;
    }

    readonly property var runningOnlyApps: {
        const toplevels = Hypr.toplevels.values;
        const pinnedIds = DockSettings.pinnedApps;
        const classMap = {};

        for (const t of toplevels) {
            const cls = t.lastIpcObject?.class;
            if (!cls) continue;
            if (!classMap[cls]) classMap[cls] = [];
            classMap[cls].push(t);
        }

        const result = [];
        for (const [cls, tls] of Object.entries(classMap)) {
            const entry = DesktopEntries.heuristicLookup(cls);
            const entryId = entry?.id;
            if (entryId && pinnedIds.includes(entryId)) continue;
            result.push({ className: cls, toplevels: tls, entry: entry });
        }
        return result;
    }

    readonly property bool hasContent: DockSettings.pinnedApps.length > 0 || runningOnlyApps.length > 0

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: row.implicitHeight + padding * 2

    onToplevelsByEntryIdChanged: {
        if (updateMenuContext) updateMenuContext();
    }

    onRunningOnlyAppsChanged: {
        if (updateMenuContext) updateMenuContext();
    }

    onContextMenuOpenChanged: {
        if (!contextMenuOpen) updateMenuContext = null;
    }

    onEditModeChanged: {
        if (!editMode) {
            const arr = currentOrder();
            if (arr.length === DockSettings.pinnedApps.length && arr.join() !== DockSettings.pinnedApps.join())
                DockSettings.pinnedApps = arr;
        }
    }

    function currentOrder(): var {
        const arr = [];
        if (typeof visualModel !== "undefined" && visualModel.items) {
            for (let i = 0; i < visualModel.items.count; i++)
                arr.push(visualModel.items.get(i).model.modelData);
        }
        return arr;
    }

    function removePinned(appId: string): void {
        DockSettings.pinnedApps = currentOrder().filter(id => id !== appId);
    }

    function getAppEntry(id: string): var {
        if (!id) return null;
        for (let i = 0; i < Apps.list.length; ++i) {
            if (Apps.list[i].id === id) {
                return Apps.list[i].entry;
            }
        }
        return null;
    }

    function focusWindow(toplevel): void {
        const addr = toplevel.address;
        const wsId = toplevel.workspace?.id;

        if (wsId !== undefined) {
            Hypr.dispatch(Hypr.usingLua
                ? `hl.dsp.focus({ workspace = "${wsId}" })`
                : `workspace ${wsId}`);
        }

        Hypr.dispatch(Hypr.usingLua
            ? `hl.dsp.window.focus({ window = "address:0x${addr}" })`
            : `focuswindow address:0x${addr}`);

        root.screenState.dock = false;
    }

    function closeWindow(toplevel): void {
        const addr = toplevel.address;
        Hypr.dispatch(Hypr.usingLua
            ? `hl.dsp.window.close({ window = "address:0x${addr}" })`
            : `closewindow address:0x${addr}`);
    }

    function openContextMenuAt(sourceItem: Item, mouseX: real, mouseY: real, items: var): void {
        if (!contextMenu.parent) return;
        const pos = sourceItem.mapToItem(contextMenu.parent, mouseX, mouseY);

        const tl = root.mapToItem(contextMenu.parent, 0, 0);
        const menuWidth = 260;
        const clampedX = Math.max(tl.x, Math.min(pos.x, tl.x + root.width - menuWidth));

        contextMenu.open(clampedX, pos.y, items, root.edge, Qt.rect(tl.x, tl.y, root.width, root.height));
    }

    function openPinnedAppMenu(sourceItem: Item, mouseX: real, mouseY: real, appId: string, index: int): void {
        const generateItems = () => {
            const instances = toplevelsByEntryId[appId] ?? [];
            const items = [];

            if (instances.length > 0) {
                items.push({ text: Tr.tr("New instance"), icon: "add", action: () => {
                    const entry = getAppEntry(appId);
                    if (entry) Apps.launch(entry);
                    root.screenState.dock = false;
                }});

                for (let i = 0; i < instances.length; i++) {
                    const t = instances[i];
                    const title = t.title || t.lastIpcObject?.class || Tr.tr("Window");
                    items.push({ text: title, icon: "open_in_new", action: () => {
                        focusWindow(t);
                    }, closeAction: () => {
                        closeWindow(t);
                    }});
                }

                items.push({ separator: true });

                if (instances.length === 1) {
                    items.push({ text: Tr.tr("Close"), icon: "close", action: () => {
                        closeWindow(instances[0]);
                    }});
                } else {
                    items.push({ text: Tr.tr("Close all (%1)").arg(instances.length), icon: "close", action: () => {
                        for (const t of instances) closeWindow(t);
                    }});
                }

                items.push({ separator: true });
            }

            items.push({ text: Tr.tr("Unpin"), icon: "keep_off", action: () => {
                root.removePinned(appId);
            }});
            items.push({ text: Tr.tr("Edit"), icon: "edit", action: () => {
                root.editMode = true;
            }});
            items.push({ text: Tr.tr("Add app"), icon: "add_circle_outline", action: () => {
                root.screenState.launcherPickCallback = (app) => {
                    let arr = [...DockSettings.pinnedApps];
                    if (!arr.includes(app.id)) {
                        arr.push(app.id);
                        DockSettings.pinnedApps = arr;
                    }
                };
                root.screenState.launcher = true;
                root.screenState.dock = false;
            }});

            return items;
        };

        root.updateMenuContext = () => {
            if (contextMenu.expanded) {
                contextMenu.menuItems = generateItems();
            }
        };

        openContextMenuAt(sourceItem, mouseX, mouseY, generateItems());
    }

    function openRunningAppMenu(sourceItem: Item, mouseX: real, mouseY: real, className: string): void {
        const generateItems = () => {
            let currentToplevels = [];
            for (let i = 0; i < runningOnlyApps.length; i++) {
                if (runningOnlyApps[i].className === className) {
                    currentToplevels = runningOnlyApps[i].toplevels;
                    break;
                }
            }

            if (currentToplevels.length === 0) return null;

            const items = [];
            const entry = DesktopEntries.heuristicLookup(className);

            items.push({ text: Tr.tr("New instance"), icon: "add", action: () => {
                if (entry) entry.execute();
                root.screenState.dock = false;
            }});

            for (let i = 0; i < currentToplevels.length; i++) {
                const t = currentToplevels[i];
                const title = t.title || className;
                items.push({ text: title, icon: "open_in_new", action: () => {
                    focusWindow(t);
                }, closeAction: () => {
                    closeWindow(t);
                }});
            }

            items.push({ separator: true });

            if (currentToplevels.length === 1) {
                items.push({ text: Tr.tr("Close"), icon: "close", action: () => {
                    closeWindow(currentToplevels[0]);
                }});
            } else {
                items.push({ text: Tr.tr("Close all (%1)").arg(currentToplevels.length), icon: "close", action: () => {
                    for (const t of currentToplevels) closeWindow(t);
                }});
            }

            items.push({ separator: true });

            items.push({ text: Tr.tr("Pin to dock"), icon: "push_pin", action: () => {
                if (entry) {
                    let arr = [...DockSettings.pinnedApps];
                    if (!arr.includes(entry.id)) {
                        arr.push(entry.id);
                        DockSettings.pinnedApps = arr;
                    }
                }
            }});

            return items;
        };

        root.updateMenuContext = () => {
            if (contextMenu.expanded) {
                const newItems = generateItems();
                if (newItems === null) {
                    contextMenu.close();
                } else {
                    contextMenu.menuItems = newItems;
                }
            }
        };

        const initialItems = generateItems();
        if (initialItems) {
            openContextMenuAt(sourceItem, mouseX, mouseY, initialItems);
        }
    }

    function openEmptySpaceMenu(sourceItem: Item, mouseX: real, mouseY: real): void {
        const items = [];

        items.push({ text: Tr.tr("Add app"), icon: "add_circle_outline", action: () => {
            root.screenState.launcherPickCallback = (app) => {
                let arr = [...DockSettings.pinnedApps];
                if (!arr.includes(app.id)) {
                    arr.push(app.id);
                    DockSettings.pinnedApps = arr;
                }
            };
            root.screenState.launcher = true;
            root.screenState.dock = false;
        }});
        items.push({ text: Tr.tr("Edit dock"), icon: "edit", action: () => {
            root.editMode = true;
        }});

        openContextMenuAt(sourceItem, mouseX, mouseY, items);
    }

    Behavior on itemSize {
        Anim {}
    }

    Connections {
        target: root.screenState
        function onDockChanged() {
            if (!root.screenState.dock) {
                root.editMode = false;
                contextMenu.close();
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        z: -1

        onPressAndHold: root.editMode = true
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        z: -1

        onClicked: (mouse) => {
            root.openEmptySpaceMenu(root, mouse.x, mouse.y);
        }
    }

    Grid {
        id: row

        anchors.centerIn: parent
        columns: root.vertical ? 1 : 64
        rowSpacing: root.itemSpacing
        columnSpacing: root.itemSpacing
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        ListView {
            id: listView
            readonly property real span: count * root.itemSize + Math.max(0, count - 1) * root.itemSpacing
            width: root.vertical ? root.itemSize : span
            height: root.vertical ? span : root.itemSize
            orientation: root.vertical ? ListView.Vertical : ListView.Horizontal
            spacing: root.itemSpacing
            interactive: false

            displaced: Transition {
                Anim { properties: "x,y" }
            }

            model: DelegateModel {
                id: visualModel
                model: DockSettings.pinnedApps

                delegate: DropArea {
                    id: delegateRoot

                    required property string modelData
                    required property int index

                    readonly property var entry: root.getAppEntry(modelData)
                    readonly property var instances: root.toplevelsByEntryId[modelData] ?? []
                    readonly property int instanceCount: instances.length

                    width: root.itemSize
                    height: root.itemSize

                    keys: ["dockItem"]

                    onEntered: (drag) => {
                        if (drag.source.visualIndex !== undefined) {
                            let from = drag.source.visualIndex;
                            let to = delegateRoot.DelegateModel.itemsIndex;
                            if (from !== to) {
                                visualModel.items.move(from, to);
                            }
                        }
                    }

                    Item {
                        id: contentItem

                        property int visualIndex: delegateRoot.DelegateModel.itemsIndex

                        width: root.itemSize
                        height: root.itemSize
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.verticalCenter: parent.verticalCenter

                        Drag.active: dragHandler.active
                        Drag.source: contentItem
                        Drag.keys: ["dockItem"]
                        Drag.hotSpot.x: width / 2
                        Drag.hotSpot.y: height / 2
                        states: [
                            State {
                                when: dragHandler.active
                                ParentChange {
                                    target: contentItem
                                    parent: listView
                                }
                                AnchorChanges {
                                    target: contentItem
                                    anchors.horizontalCenter: undefined
                                    anchors.verticalCenter: undefined
                                }
                                PropertyChanges {
                                    target: contentItem
                                    opacity: 0.8
                                    z: 10
                                }
                            }
                        ]

                        DragHandler {
                            id: dragHandler
                            enabled: root.editMode
                            target: contentItem
                            xAxis.enabled: true
                            yAxis.enabled: false
                        }

                        Surface {
                            anchors.fill: parent
                            radius: Tokens.rounding.large
                            visible: !DockSettings.iconFill
                        }

                        StateLayer {
                            radius: Tokens.rounding.large
                            anchors.fill: parent
                            disabled: root.editMode
                            onClicked: {
                                if (root.editMode) return;
                                if (delegateRoot.instanceCount > 0) {
                                    root.focusWindow(delegateRoot.instances[0]);
                                } else if (entry) {
                                    Apps.launch(entry);
                                    root.screenState.dock = false;
                                }
                            }
                            onPressAndHold: root.editMode = true
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: (mouse) => {
                                root.openPinnedAppMenu(contentItem, mouse.x, mouse.y, delegateRoot.modelData, delegateRoot.index);
                            }
                        }

                        TintedIcon {
                            asynchronous: true
                            source: IconThemes.icon(entry?.icon, "image-missing")
                            width: root.iconSize
                            height: root.iconSize
                            anchors.centerIn: parent
                            tint: DockSettings.iconTint
                            colour: DockSettings.tintColour
                            saturation: DockSettings.iconSaturation
                        }

                        Rectangle {
                            visible: delegateRoot.instanceCount > 0 && !root.editMode
                            anchors.bottom: parent.bottom
                            anchors.right: parent.right
                            anchors.bottomMargin: -2
                            anchors.rightMargin: -2
                            width: Math.max(badgeText.implicitWidth + 8, height)
                            height: badgeText.implicitHeight + 4
                            radius: height / 2
                            color: Colours.palette.m3tertiary
                            border.width: 2
                            border.color: Colours.palette.m3surface
                            z: 5

                            StyledText {
                                id: badgeText
                                anchors.centerIn: parent
                                    text: delegateRoot.instanceCount
                                color: Colours.palette.m3onTertiary
                                font: Tokens.font.label.small
                            }
                        }

                        Rectangle {
                            visible: root.editMode
                            width: root.iconSize * 0.4
                            height: width
                            radius: width / 2
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: -width / 4
                            anchors.rightMargin: -width / 4
                            z: 10

                            color: Colours.palette.m3error
                            border.width: 2
                            border.color: Colours.palette.m3surface

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: "remove"
                                color: Colours.palette.m3onError
                                fontStyle: Tokens.font.icon.small
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.removePinned(delegateRoot.modelData)
                            }
                        }

                        SequentialAnimation on rotation {
                            running: root.editMode && !dragHandler.active
                            loops: Animation.Infinite
                            onRunningChanged: if (!running)
                                parent.rotation = 0
                            Anim { from: 0; to: 3; duration: 150; type: Anim.DefaultEffects }
                            Anim { from: 3; to: -3; duration: 300; type: Anim.DefaultEffects }
                            Anim { from: -3; to: 0; duration: 150; type: Anim.DefaultEffects }
                        }
                    }
                }
            }
        }

        Rectangle {
            visible: DockSettings.pinnedApps.length > 0 && root.runningOnlyApps.length > 0
            width: root.vertical ? root.itemSize * 0.5 : 2
            height: root.vertical ? 2 : root.itemSize * 0.5
            radius: Tokens.rounding.full
            color: Colours.palette.m3outlineVariant
            opacity: 0.6
        }

        Repeater {
            model: root.runningOnlyApps

            delegate: Item {
                id: runningItem

                required property var modelData
                required property int index

                readonly property string className: modelData.className
                readonly property var toplevels: modelData.toplevels
                readonly property var appEntry: modelData.entry

                width: root.itemSize
                height: root.itemSize

                Surface {
                    anchors.fill: parent
                    radius: Tokens.rounding.large
                    visible: !DockSettings.iconFill
                }

                StateLayer {
                    radius: Tokens.rounding.large
                    anchors.fill: parent
                    onClicked: {
                        if (root.editMode) return;
                        root.focusWindow(runningItem.toplevels[0]);
                    }
                    onPressAndHold: root.editMode = true
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onClicked: (mouse) => {
                        root.openRunningAppMenu(runningItem, mouse.x, mouse.y, runningItem.className);
                    }
                }

                TintedIcon {
                    asynchronous: true
                    source: IconThemes.icon(runningItem.appEntry?.icon ?? runningItem.className, "image-missing")
                    width: root.iconSize
                    height: root.iconSize
                    anchors.centerIn: parent
                    tint: DockSettings.iconTint
                    colour: DockSettings.tintColour
                    saturation: DockSettings.iconSaturation
                }

                Rectangle {
                    visible: runningItem.toplevels.length > 0
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.bottomMargin: -2
                    anchors.rightMargin: -2
                    width: Math.max(runBadgeText.implicitWidth + 8, height)
                    height: runBadgeText.implicitHeight + 4
                    radius: height / 2
                    color: Colours.palette.m3tertiary
                    border.width: 2
                    border.color: Colours.palette.m3surface
                    z: 5

                    StyledText {
                        id: runBadgeText
                        anchors.centerIn: parent
                        text: runningItem.toplevels.length
                        color: Colours.palette.m3onTertiary
                        font: Tokens.font.label.small
                    }
                }
            }
        }

        Item {
            width: root.itemSize
            height: root.itemSize
            visible: !root.hasContent && !root.editMode

            StateLayer {
                radius: Tokens.rounding.large
                onClicked: {
                    root.screenState.launcherPickCallback = (app) => {
                        let arr = [...DockSettings.pinnedApps];
                        if (!arr.includes(app.id)) {
                            arr.push(app.id);
                            DockSettings.pinnedApps = arr;
                        }
                    };
                    root.screenState.launcher = true;
                    root.screenState.dock = false;
                }
            }

            MaterialIcon {
                text: "add"
                color: Colours.palette.m3onSurface
                fontStyle: Tokens.font.icon.extraLarge
                anchors.centerIn: parent
            }
        }

        Item {
            width: root.itemSize
            height: root.itemSize
            visible: !root.hasContent || root.editMode

            StateLayer {
                radius: Tokens.rounding.large
                onClicked: root.editMode = !root.editMode
            }

            MaterialIcon {
                text: root.editMode ? "check" : "edit"
                color: Colours.palette.m3onSurface
                fontStyle: Tokens.font.icon.large
                anchors.centerIn: parent
            }
        }
    }

    DockContextMenu {
        id: contextMenu
    }
}
