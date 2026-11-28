pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// camada Eclipse — escrito à mão. O HyprlandData do ii em cima do Quickshell.Hyprland.
Singleton {
    readonly property var windowList: Hyprland.toplevels.values.map(t => t.lastIpcObject ?? ({}))
    readonly property var activeWorkspace: Hyprland.focusedWorkspace?.lastIpcObject ?? ({
            id: Hyprland.focusedWorkspace?.id ?? 1
        })
    readonly property var monitors: Hyprland.monitors.values.map(m => m.lastIpcObject ?? ({}))
}
