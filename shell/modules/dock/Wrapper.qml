pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property var panels

    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)
    readonly property var windows: monitor?.activeWorkspace?.toplevels.values ?? []
    readonly property bool hasSpecial: (monitor?.lastIpcObject.specialWorkspace?.name.length ?? 0) > 0
    readonly property bool hasFullscreen: windows.some(t => t.lastIpcObject.fullscreen > 1)
    readonly property bool workspaceEmpty: monitor?.activeWorkspace ? windows.length === 0 && !hasSpecial : false
    readonly property bool pinnedVisible: DockSettings.pinned && !hasFullscreen
    readonly property bool alwaysVisible: !screenState.launcher && (pinnedVisible || (DockSettings.showOnEmpty && workspaceEmpty))
    readonly property string edge: ShellExtras.dockEdge
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property real gap: ShellExtras.dockIsland ? ShellExtras.islandGap : 0
    readonly property real reservedHeight: pinnedVisible ? (vertical ? content.implicitWidth : content.implicitHeight) + gap : 0

    readonly property bool dashOverlap: screenState.dashboard && ShellExtras.dashEdge === edge
    readonly property bool shouldBeActive: Features.on("dock") && !dashOverlap && (screenState.dock || alwaysVisible)

    property real offsetScale: shouldBeActive ? 0 : 1
    property bool editMode: false
    property bool contextMenuOpen: false
    property real contextMenuHeight: 0
    property rect contextMenuRect

    property bool loadedOnce: false

    visible: offsetScale < 1
    implicitHeight: content.implicitHeight
    implicitWidth: content.implicitWidth || 300
    width: implicitWidth
    opacity: 1 - offsetScale

    onShouldBeActiveChanged: {
        if (shouldBeActive)
            loadedOnce = true;
        if (shouldBeActive)
            implicitHeight = Qt.binding(() => content.implicitHeight);
        else
            implicitHeight = implicitHeight;
    }

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        active: root.shouldBeActive || root.visible || root.loadedOnce

        sourceComponent: Content {
            screenState: root.screenState
            panels: root.panels
            editMode: root.editMode
            onEditModeChanged: root.editMode = editMode
            onContextMenuOpenChanged: root.contextMenuOpen = contextMenuOpen
            onContextMenuHeightChanged: root.contextMenuHeight = contextMenuHeight
            onContextMenuRectChanged: root.contextMenuRect = contextMenuRect
        }
    }
}
