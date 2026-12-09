pragma ComponentBehavior: Bound

import "popouts" as BarPopouts
import "components"
import "components/workspaces"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen
    readonly property int vPadding: Tokens.padding.large

    // Settings previews draw the bar along another edge than the configured one.
    property string previewPosition
    readonly property string position: previewPosition || Config.bar.position
    readonly property bool isHorizontal: position === "top" || position === "bottom"

    readonly property real spacing: Tokens.spacing.medium

    readonly property list<EntrySection> sections: [startSection, centerSection, endSection]

    readonly property real freeStart: isHorizontal ? startSection.x + startSection.width + spacing : startSection.y + startSection.height + spacing
    readonly property real freeEnd: isHorizontal ? endSection.x - spacing : endSection.y - spacing
    readonly property real centerOffset: {
        const size = isHorizontal ? centerSection.implicitWidth : centerSection.implicitHeight;
        const mid = (isHorizontal ? width : height) / 2;
        const lo = freeStart + size / 2;
        const hi = freeEnd - size / 2;
        const c = lo > hi ? (freeStart + freeEnd) / 2 : Math.max(lo, Math.min(hi, mid));
        return Math.round(c - mid);
    }

    Config.screen: screen.name
    states: [
        State {
            name: "horizontal"
            when: root.isHorizontal

            AnchorChanges {
                target: startSection
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
            }
            AnchorChanges {
                target: centerSection
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
            }
            AnchorChanges {
                target: endSection
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
            }
            PropertyChanges {
                target: startSection
                anchors.leftMargin: root.vPadding
                anchors.topMargin: 0
            }
            PropertyChanges {
                target: endSection
                anchors.rightMargin: root.vPadding
                anchors.bottomMargin: 0
            }
        },
        State {
            name: "vertical"
            when: !root.isHorizontal

            AnchorChanges {
                target: startSection
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
            }
            AnchorChanges {
                target: centerSection
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
            }
            AnchorChanges {
                target: endSection
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
            }
            PropertyChanges {
                target: startSection
                anchors.topMargin: root.vPadding
                anchors.leftMargin: 0
            }
            PropertyChanges {
                target: endSection
                anchors.bottomMargin: root.vPadding
                anchors.rightMargin: 0
            }
        }
    ]

    function entryAt(pos: real): EntryWrapper {
        const x = isHorizontal ? pos : width / 2;
        const y = isHorizontal ? height / 2 : pos;

        for (const section of root.sections) {
            const local = section.mapFromItem(root, x, y);
            const wrapper = section.childAt(local.x, local.y) as EntryWrapper;
            if (wrapper?.visible)
                return wrapper;
        }
        return null;
    }

    function keyFor(wrapper: Item, shown: int): string {
        const zone = sectionIdFor(wrapper);
        if (!zone)
            return "";
        const all = Config.bar.entries[zone].values;
        let n = -1;
        for (let i = 0; i < all.length; i++)
            if (all[i].enabled && Features.slotOn("bar", all[i].id) && ++n === shown)
                return all[i].id === "spacer" ? "" : `${zone}:${i}`;
        return "";
    }

    function closeTray(): void {
        if (!Config.bar.tray.compact)
            return;

        for (const section of root.sections) {
            for (let i = 0; i < section.count; i++) {
                const wrapper = section.itemAt(i) as EntryWrapper;
                if (!wrapper)
                    continue;
                const tray = wrapper.item as Tray;
                if (tray)
                    tray.expanded = false;
            }
        }
    }

    function sectionIdFor(wrapper: EntryWrapper): string {
        if (wrapper.parent === startSection)
            return "start";
        if (wrapper.parent === centerSection)
            return "center";
        if (wrapper.parent === endSection)
            return "end";
        return "";
    }

    function checkPopout(pos: real): void {
        const ch = root.entryAt(pos);

        if (ch?.entryId !== "tray")
            closeTray();

        if (!ch) {
            if (popouts.hasCurrent && (popouts.currentName === "dockcontext" || popouts.currentName === "dockhover" || popouts.currentName === "activewindow")) return;
            popouts.hasCurrent = false;
            return;
        }

        const id = ch.entryId;
        const top = isHorizontal ? ch.mapToItem(root, 0, 0).x : ch.mapToItem(root, 0, 0).y;
        popouts.currentSection = root.sectionIdFor(ch);

        if (id === "statusIcons" && Config.bar.popouts.statusIcons) {
            const items = (ch.item as StatusIcons).items;
            const icon = items.childAt(isHorizontal ? mapToItem(items, pos, 0).x : items.width / 2, isHorizontal ? items.height / 2 : mapToItem(items, 0, pos).y);
            if (icon) {
                popouts.currentName = icon.name;
                popouts.currentCenter = isHorizontal ? icon.mapToItem(null, icon.implicitWidth / 2, 0).x : icon.mapToItem(null, 0, icon.implicitHeight / 2).y;
                popouts.hasCurrent = true;
            } else {
                popouts.hasCurrent = false;
            }
        } else if (id === "tray" && Config.bar.popouts.tray && !screenState.sidebar) {
            const tray = ch.item as Tray;
            const mouseMap = mapToItem(tray.expandIcon, isHorizontal ? pos : tray.implicitWidth / 2, isHorizontal ? tray.implicitHeight / 2 : pos);
            if (!Config.bar.tray.compact || (tray.expanded && !tray.expandIcon.contains(mouseMap))) {
                const traySize = isHorizontal ? tray.layout.implicitWidth : tray.layout.implicitHeight;
                const index = Math.floor(((pos - top - tray.padding * 2 + tray.spacing) / traySize) * tray.items.count);
                const trayItem = tray.items.itemAt(index);
                if (trayItem) {
                    popouts.currentName = `traymenu${index}`;
                    popouts.currentCenter = isHorizontal ? trayItem.mapToItem(null, trayItem.implicitWidth / 2, 0).x : trayItem.mapToItem(null, 0, trayItem.implicitHeight / 2).y;
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
                tray.expanded = true;
            }
        } else if (id === "activeWindow" && Config.bar.popouts.activeWindow && Config.bar.activeWindow.showOnHover && Hypr.activeToplevel) {
            const item = ch.item as Item;
            if (item) {
                const relPos = pos - top;
                const inside = isHorizontal ? (relPos >= 0 && relPos <= item.implicitWidth) : (relPos >= 0 && relPos <= item.implicitHeight);
                if (inside) {
                    popouts.currentName = id.toLowerCase();
                    popouts.currentCenter = isHorizontal ? item.mapToItem(null, item.implicitWidth / 2, 0).x : (item.mapToItem(null, 0, item.implicitHeight / 2).y ?? 0);
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
            }
        } else if (id === "dock") {
            if (popouts.hasCurrent && (popouts.currentName === "dockcontext" || popouts.currentName === "activewindow")) return;

            const item = ch.item;
            if (item && typeof item.handleHover === "function") {
                const relPos = pos - top;
                item.handleHover(relPos, isHorizontal, popouts);
                return;
            }
            popouts.hasCurrent = false;
        } else if (id === "github") {
            const item = ch.item as Item;
            if (item) {
                const relPos = pos - top;
                const inside = isHorizontal ? (relPos >= 0 && relPos <= item.implicitWidth) : (relPos >= 0 && relPos <= item.implicitHeight);
                if (inside) {
                    popouts.currentName = "github";
                    popouts.currentCenter = isHorizontal ? item.mapToItem(null, item.implicitWidth / 2, 0).x : (item.mapToItem(null, 0, item.implicitHeight / 2).y ?? 0);
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
            }
        } else if (id === "spotify") {
            const item = ch.item as Item;
            if (item) {
                const relPos = pos - top;
                const inside = isHorizontal ? (relPos >= 0 && relPos <= item.implicitWidth) : (relPos >= 0 && relPos <= item.implicitHeight);
                if (inside) {
                    popouts.currentName = "spotify";
                    popouts.currentCenter = isHorizontal ? item.mapToItem(null, item.implicitWidth / 2, 0).x : (item.mapToItem(null, 0, item.implicitHeight / 2).y ?? 0);
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
            }
        } else {
            popouts.hasCurrent = false;
        }
    }

    function handleWheel(pos: real, angleDelta: point): void {
        const ch = root.entryAt(pos);
        if (ch?.entryId === "workspaces" && Config.bar.scrollActions.workspaces) {
            const mon = Hypr.monitorFor(screen);
            const specialWs = mon?.lastIpcObject.specialWorkspace.name;
            if (specialWs?.length > 0)
                Hypr.dispatch(Hypr.usingLua ? `hl.dsp.workspace.toggle_special("${specialWs.slice(8)}")` : `togglespecialworkspace ${specialWs.slice(8)}`);
            else if (angleDelta.y < 0 ? (mon.activeWorkspace?.id ?? 1) < Parallax.maxWorkspaces : mon.activeWorkspace?.id > 1)
                Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ workspace = "r${angleDelta.y > 0 ? "-" : "+"}1" })` : `workspace r${angleDelta.y > 0 ? "-" : "+"}1`);
        } else if ((isHorizontal ? pos < screen.width / 2 : pos < screen.height / 2) && Config.bar.scrollActions.volume) {
            if (angleDelta.y > 0)
                Audio.incrementVolume();
            else if (angleDelta.y < 0)
                Audio.decrementVolume();
        } else if (Config.bar.scrollActions.brightness) {
            const monitor = Brightness.getMonitorForScreen(screen);
            if (angleDelta.y > 0)
                monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
            else if (angleDelta.y < 0)
                monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
        }
    }

    EntrySection {
        id: startSection

        values: root.Config.bar.entries.start.values
    }

    EntrySection {
        id: centerSection

        values: root.Config.bar.entries.center.values

        anchors.horizontalCenterOffset: root.isHorizontal ? root.centerOffset : 0
        anchors.verticalCenterOffset: root.isHorizontal ? 0 : root.centerOffset
    }

    EntrySection {
        id: endSection

        values: root.Config.bar.entries.end.values
    }

    component EntrySection: GridLayout {
        id: section

        required property var values

        readonly property int count: repeater.count

        columns: root.isHorizontal ? -1 : 1
        rows: root.isHorizontal ? 1 : -1
        flow: root.isHorizontal ? GridLayout.LeftToRight : GridLayout.TopToBottom

        columnSpacing: root.spacing
        rowSpacing: root.spacing

        function itemAt(index: int): Item {
            return repeater.itemAt(index);
        }

        Repeater {
            id: repeater

            model: ScriptModel {
                values: section.values.filter(e => e.enabled && Features.slotOn("bar", e.id))
            }

            delegate: EntryChooser {}
        }
    }

    component EntryChooser: DelegateChooser {
        role: "id"

        DelegateChoice {
            roleValue: "spacer"
            delegate: EntryWrapper {
                Layout.fillHeight: !root.isHorizontal && enabled
                Layout.fillWidth: root.isHorizontal && enabled
            }
        }
        DelegateChoice {
            roleValue: "logo"
            delegate: EntryWrapper {
                OsIcon {
                    objectName: "taskbarLogo"
                }
            }
        }
        DelegateChoice {
            roleValue: "workspaces"
            delegate: EntryWrapper {
                Workspaces {
                    objectName: "taskbarWorkspaces"
                    screen: root.screen
                    fullscreen: root.fullscreen
                }
            }
        }
        DelegateChoice {
            roleValue: "dock"
            delegate: EntryWrapper {
                Layout.fillWidth: true
                visible: !root.fullscreen
                Dock {
                    bar: root
                }
            }
        }
        DelegateChoice {
            roleValue: "activeWindow"
            delegate: EntryWrapper {
                ActiveWindow {
                    objectName: "taskbarActiveWindow"
                    bar: root
                    monitor: Brightness.getMonitorForScreen(root.screen)
                }
            }
        }
        DelegateChoice {
            roleValue: "tray"
            delegate: EntryWrapper {
                Tray {
                    objectName: "taskbarTray"
                }
            }
        }
        DelegateChoice {
            roleValue: "clock"
            delegate: EntryWrapper {
                Clock {
                    objectName: "taskbarClock"
                }
            }
        }
        DelegateChoice {
            roleValue: "statusIcons"
            delegate: EntryWrapper {
                StatusIcons {
                    objectName: "taskbarStatusIcons"
                }
            }
        }
        DelegateChoice {
            roleValue: "github"
            delegate: EntryWrapper {
                visible: enabled && !root.fullscreen && GithubStore.available
                GithubActivity {
                    popouts: root.popouts
                }
            }
        }
        DelegateChoice {
            roleValue: "spotify"
            delegate: EntryWrapper {
                visible: enabled && !root.fullscreen && (!Config.bar.spotify.autoHide || Players.list.length > 0)
                Spotify {
                    objectName: "taskbarSpotify"
                    popouts: root.popouts
                }
            }
        }
        DelegateChoice {
            roleValue: "power"
            delegate: EntryWrapper {
                Power {
                    objectName: "taskbarPowerButton"
                    screenState: root.screenState
                }
            }
        }
    }

    component EntryWrapper: Item {
        required property var modelData
        required property int index
        default property Item item
        readonly property string entryId: modelData.id

        Layout.alignment: root.isHorizontal ? Qt.AlignVCenter : Qt.AlignHCenter

        implicitWidth: item?.implicitWidth ?? 0
        implicitHeight: item?.implicitHeight ?? 0

        readonly property string key: Editor.active ? root.keyFor(this, index) : ""
        readonly property bool marked: key !== "" && Editor.barItem === key

        property Item mark: StyledRect {
            anchors.fill: parent
            anchors.margins: -4
            visible: opacity > 0
            opacity: parent?.marked ? 1 : 0
            radius: Tokens.rounding.small
            color: Qt.alpha(Colours.palette.m3primary, 0.18)
            border.width: 2
            border.color: Colours.palette.m3primary

            Behavior on opacity {
                Anim {}
            }
        }

        children: [item, mark]
    }
}
