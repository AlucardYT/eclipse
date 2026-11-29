pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Eclipse.Config
import qs.components
import qs.services
import "./components"

Item {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)

    signal closeRequested

    focus: true

    Keys.onEscapePressed: event => {
        event.accepted = true;
        root.closeRequested();
    }

    Keys.onLeftPressed: event => {
        event.accepted = true;
        if (OverviewState.activeTab === 0) {
            const workspaces = OverviewState.getNormalWorkspaces(root.monitor);
            if (workspaces.length > 0) {
                const curIdx = workspaces.findIndex(w => w.id === Hypr.focusedWorkspace?.id);
                if (curIdx > 0) {
                    OverviewState.focusWorkspace(workspaces[curIdx - 1].id);
                }
            }
        }
    }

    Keys.onRightPressed: event => {
        event.accepted = true;
        if (OverviewState.activeTab === 0) {
            const workspaces = OverviewState.getNormalWorkspaces(root.monitor);
            if (workspaces.length > 0) {
                const curIdx = workspaces.findIndex(w => w.id === Hypr.focusedWorkspace?.id);
                if (curIdx >= 0 && curIdx < workspaces.length - 1) {
                    OverviewState.focusWorkspace(workspaces[curIdx + 1].id);
                }
            }
        }
    }

    StyledRect {
        id: bg
        anchors.fill: parent
        color: Colours.tPalette.m3surface
        opacity: Colours.transparency.enabled ? 0.55 : 0.75

        TapHandler {
            onTapped: root.focus = true
        }
    }

    Item {
        anchors.fill: parent

        Header {
            id: header
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            onCloseRequested: root.closeRequested()
        }

        NavigationFooter {
            id: footer
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Tokens.padding.medium
        }

        Item {
            anchors.top: header.bottom
            anchors.bottom: footer.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: Tokens.padding.small
            anchors.bottomMargin: Tokens.padding.small
            clip: false

            WorkspaceCarousel {
                anchors.centerIn: parent
                width: parent.width
                monitor: root.monitor
                opacity: OverviewState.activeTab === 0 ? 1 : 0
                visible: opacity > 0
                enabled: OverviewState.activeTab === 0
                onCloseRequested: root.closeRequested()

                Behavior on opacity { Anim { type: Anim.DefaultEffects } }
            }

            SpecialCarousel {
                anchors.centerIn: parent
                width: parent.width
                monitor: root.monitor
                opacity: OverviewState.activeTab === 1 ? 1 : 0
                visible: opacity > 0
                enabled: OverviewState.activeTab === 1
                onCloseRequested: root.closeRequested()

                Behavior on opacity { Anim { type: Anim.DefaultEffects } }
            }

            AllWindowsGrid {
                anchors.fill: parent
                monitor: root.monitor
                opacity: OverviewState.activeTab === 2 ? 1 : 0
                visible: opacity > 0
                enabled: OverviewState.activeTab === 2
                onCloseRequested: root.closeRequested()

                Behavior on opacity { Anim { type: Anim.DefaultEffects } }
            }
        }
    }
}
