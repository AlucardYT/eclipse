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

    readonly property bool onSpecial: (Hypr.monitorFor(screen)?.lastIpcObject?.specialWorkspace?.name.length ?? 0) > 0
    readonly property bool hasTiled: Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.some(t => !t.lastIpcObject?.floating && !(t.lastIpcObject?.fullscreen > 0)) ?? false
    property bool dismissed
    readonly property bool shouldBeActive: Features.on("recordbar") && Recorder.running && !dismissed && !hasTiled && !onSpecial && !(screenState.utilities && Config.utilities.enabled) && !screenState.sidebar && !(screenState.session && Config.session.enabled)
    property real offsetScale: shouldBeActive ? 0 : 1

    visible: offsetScale < 1
    anchors.bottomMargin: Config.bar.position === "bottom" ? 0 : (-implicitHeight - 5) * offsetScale
    anchors.topMargin: Config.bar.position === "bottom" ? (-implicitHeight - 5) * offsetScale : 0
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    Connections {
        target: Recorder

        function onRunningChanged(): void {
            root.dismissed = false;
            if (Recorder.running)
                Hyprland.refreshToplevels();
        }
    }

    Behavior on offsetScale {
        Anim {}
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: root.dismissed = true
    }

    Loader {
        id: content

        anchors.left: parent.left
        anchors.top: parent.top

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {}
    }
}
