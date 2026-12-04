pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config
import qs.services

Singleton {
    id: root

    readonly property bool enabled: Features.on("parallax")
    readonly property real zoom: Math.max(1, ShellExtras.parallaxZoom)
    readonly property bool vertical: ShellExtras.parallaxDirection === "vertical"
    readonly property bool inverted: ShellExtras.parallaxInvert
    readonly property int duration: ShellExtras.parallaxDuration
    readonly property bool widgets: ShellExtras.parallaxWidgets
    readonly property real widgetsFactor: ShellExtras.parallaxWidgetsFactor
    readonly property int maxWorkspaces: 20
    readonly property int wsCount: Math.max(2, ShellExtras.parallaxWorkspaces > 0 ? ShellExtras.parallaxWorkspaces : root.maxWorkspaces)

    function view(screen: var): var {
        if (!root.enabled || !screen)
            return [0, 0];
        const id = Math.max(1, Hypr.monitorFor(screen)?.activeWorkspace?.id ?? 1);
        const pos = (Math.min(id, root.wsCount) - 1) / (root.wsCount - 1) * 2 - 1;
        const p = root.inverted ? -pos : pos;
        const st = ShellState.forScreen(screen);
        const aiSide = GlobalConfig.forScreen(screen.name).bar.position === "right" ? 0.5 : -0.5;
        const side = !ShellExtras.parallaxSidebar ? 0 : (st?.sidebar ?? false) ? 0.5 : (st?.assistant ?? false) ? aiSide : 0;
        const clamp = v => Math.max(-1, Math.min(1, v));
        return root.vertical ? [clamp(side), p] : [clamp(p + side), 0];
    }
}
