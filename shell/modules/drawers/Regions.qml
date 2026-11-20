pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.modules.bar as Bar

Region {
    id: root

    required property Bar.BarWrapper bar
    required property Panels panels
    required property var win

    Config.screen: win.screen.name

    readonly property real borderThickness: win.contentItem.Config.border.thickness
    readonly property real clampedThickness: win.contentItem.Config.border.clampedThickness

    readonly property real barLeftWidth: Config.bar.position === "left" ? bar.clampedThickness + (win.screenState?.assistantShift ?? 0) : clampedThickness
    readonly property real barRightWidth: Config.bar.position === "right" ? bar.clampedThickness : clampedThickness
    readonly property real barTopHeight: Config.bar.position === "top" ? bar.clampedThickness : clampedThickness
    readonly property real barBottomHeight: Config.bar.position === "bottom" ? bar.clampedThickness : clampedThickness

    x: barLeftWidth + win.dragMaskPadding
    y: barTopHeight + win.dragMaskPadding
    width: win.width - barLeftWidth - barRightWidth - win.dragMaskPadding * 2
    height: win.height - barTopHeight - barBottomHeight - win.dragMaskPadding * 2
    intersection: Intersection.Xor

    R {
        panel: root.panels.dashboard
        y: 0
        height: panel.height * (1 - root.panels.dashboard.offsetScale) + root.borderThickness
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
        panel: root.panels.dock
        y: root.win.height - height
        height: {
            const base = panel.height * (1 - root.panels.dock.offsetScale) + root.borderThickness;
            return root.panels.dock.contextMenuOpen ? base + root.panels.dock.contextMenuHeight : base;
        }
    }

    R {
        id: sessionRegion

        panel: root.panels.sessionWrapper
        x: root.Config.bar.position === "right" ? 0 : root.win.width - sessionRegion.width
        width: panel.width * (1 - root.panels.session.offsetScale) + root.borderThickness + sidebarRegion.width
    }

    R {
        id: workspaceOverviewRegion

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

    // Abas clicáveis da borda direita (sidebar e utilities) precisam receber clique
    HandleRegion {
        handle: root.win.interactionWrapper?.sidebarHandle ?? null
    }

    HandleRegion {
        handle: root.win.interactionWrapper?.utilitiesHandle ?? null
    }

    component HandleRegion: Region {
        Config.screen: win.screen.name

        required property Item handle

        x: handle?.x ?? 0
        y: handle?.y ?? 0
        width: handle?.visible ? handle.width : 0
        height: handle?.visible ? handle.height : 0
        intersection: Intersection.Subtract
    }

    component R: Region {
        // QtObject regions can never inherit a screen — set it explicitly to
        // avoid a warning per binding evaluation during fullscreen transitions
        Config.screen: win.screen.name

        required property Item panel

        x: panel.x + root.panels.leftMargin
        y: panel.y + root.panels.topMargin
        width: panel.width
        height: panel.height
        intersection: Intersection.Subtract
    }
}
