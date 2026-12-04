pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.services
import qs.modules.bar as Bar

Region {
    id: root

    required property Bar.BarWrapper bar
    required property Panels panels
    required property var win

    readonly property real borderThickness: win.contentItem.Config.border.thickness
    readonly property real clampedThickness: win.contentItem.Config.border.clampedThickness

    readonly property real barLeftWidth: Config.bar.position === "left" ? bar.clampedThickness + (win.screenState?.assistantShift ?? 0) : clampedThickness
    readonly property real barRightWidth: Config.bar.position === "right" ? bar.clampedThickness : clampedThickness
    readonly property real barTopHeight: Config.bar.position === "top" ? bar.clampedThickness : clampedThickness
    readonly property real barBottomHeight: Config.bar.position === "bottom" ? bar.clampedThickness : clampedThickness

    Config.screen: win.screen.name

    x: barLeftWidth + win.dragMaskPadding
    y: barTopHeight + win.dragMaskPadding
    width: win.width - barLeftWidth - barRightWidth - win.dragMaskPadding * 2
    height: win.height - barTopHeight - barBottomHeight - win.dragMaskPadding * 2
    intersection: Intersection.Xor

    R {
        id: dashRegion

        readonly property string edge: root.panels.dashboard.edge
        readonly property real reach: (edge === "left" || edge === "right" ? panel.width : panel.height) * (1 - root.panels.dashboard.offsetScale) + root.borderThickness + root.panels.dashboard.gap

        panel: root.panels.dashboard
        x: edge === "left" ? 0 : edge === "right" ? root.win.width - dashRegion.reach : panel.x + root.panels.leftMargin
        y: edge === "top" ? 0 : edge === "bottom" ? root.win.height - dashRegion.reach : panel.y + root.panels.topMargin
        width: edge === "left" || edge === "right" ? dashRegion.reach + (edge === "left" ? root.panels.leftMargin - root.borderThickness : root.panels.rightMargin - root.borderThickness) : panel.width
        height: edge === "top" || edge === "bottom" ? dashRegion.reach + (edge === "top" ? root.panels.topMargin - root.borderThickness : root.panels.bottomMargin - root.borderThickness) : panel.height
    }

    R {
        panel: root.panels.launcher
        y: root.win.height - height
        height: panel.height * (1 - root.panels.launcher.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.emojiKb
        y: root.win.height - height
        height: panel.height * (1 - root.panels.emojiKb.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.cheatsheet
        y: root.win.height - height
        height: panel.height * (1 - root.panels.cheatsheet.offsetScale) + root.borderThickness
    }

    R {
        id: dockRegion

        readonly property string edge: root.panels.dock.edge
        readonly property real reach: (root.panels.dock.vertical ? panel.width : panel.height) * (1 - root.panels.dock.offsetScale) + root.borderThickness + root.panels.dock.gap

        panel: root.panels.dock
        x: edge === "left" ? 0 : edge === "right" ? root.win.width - dockRegion.reach : panel.x + root.panels.leftMargin
        y: edge === "top" ? 0 : edge === "bottom" ? root.win.height - dockRegion.reach : panel.y + root.panels.topMargin
        width: edge === "left" || edge === "right" ? dockRegion.reach + (edge === "left" ? root.panels.leftMargin - root.borderThickness : root.panels.rightMargin - root.borderThickness) : panel.width
        height: edge === "top" || edge === "bottom" ? dockRegion.reach + (edge === "top" ? root.panels.topMargin - root.borderThickness : root.panels.bottomMargin - root.borderThickness) : panel.height
    }

    Region {
        readonly property rect menu: root.panels.dock.contextMenuRect

        Config.screen: root.win.screen.name
        x: menu.x
        y: menu.y
        width: root.panels.dock.contextMenuOpen ? menu.width : 0
        height: root.panels.dock.contextMenuOpen ? menu.height : 0
        intersection: Intersection.Subtract
    }

    R {
        id: sessionRegion

        panel: root.panels.sessionWrapper
        x: root.Config.bar.position === "right" ? 0 : root.win.width - sessionRegion.width
        width: panel.width * (1 - root.panels.session.offsetScale) + root.borderThickness + sidebarRegion.width
    }

    R {
        panel: root.panels.workspaceOverview
        width: panel.width * (1 - root.panels.workspaceOverview.offsetScale) + root.borderThickness
    }

    R {
        id: assistantRegion

        panel: root.panels.assistant
        x: root.Config.bar.position === "right" ? root.win.width - assistantRegion.width : 0
        width: panel.width * (1 - root.panels.assistant.offsetScale) + root.borderThickness
    }

    R {
        id: sidebarRegion

        panel: root.panels.sidebar
        x: root.Config.bar.position === "right" ? 0 : root.win.width - sidebarRegion.width
        width: panel.width * (1 - root.panels.sidebar.offsetScale) + root.borderThickness
    }

    R {
        id: osdRegion

        panel: root.panels.osdWrapper
        x: root.Config.bar.position === "right" ? 0 : root.win.width - osdRegion.width
        width: panel.width * (1 - root.panels.osd.offsetScale) + root.borderThickness + sessionRegion.width
    }

    R {
        panel: root.panels.notifications
        y: Config.bar.position === "bottom" ? (panel.y + root.panels.topMargin) : 0
        height: Config.bar.position === "bottom" ? (root.win.height - y) : (panel.height + panel.y + root.panels.topMargin)
    }

    R {
        panel: root.panels.utilities
        y: root.Config.bar.position === "bottom" ? 0 : root.win.height - height
        height: panel.height * (1 - root.panels.utilities.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.recordBar
        y: root.Config.bar.position === "bottom" ? 0 : root.win.height - height
        height: panel.height * (1 - root.panels.recordBar.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.popoutsWrapper
        width: panel.width * (1 - root.panels.popoutsWrapper.offsetScale)
    }

    HandleRegion {
        handle: root.win.interactionWrapper?.sidebarHandle ?? null
    }

    HandleRegion {
        handle: root.win.interactionWrapper?.utilitiesHandle ?? null
    }

    component HandleRegion: Region {
        required property Item handle

        Config.screen: win.screen.name

        x: handle?.x ?? 0
        y: handle?.y ?? 0
        width: handle?.visible ? handle.width : 0
        height: handle?.visible ? handle.height : 0
        intersection: Intersection.Subtract
    }

    component R: Region {
        required property Item panel

        Config.screen: win.screen.name

        x: panel.x + root.panels.leftMargin
        y: panel.y + root.panels.topMargin
        width: panel.width
        height: panel.height
        intersection: Intersection.Subtract
    }
}
