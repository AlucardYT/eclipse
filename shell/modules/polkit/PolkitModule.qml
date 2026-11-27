pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Polkit 0.1
import qs.components
import qs.services

Scope {
    id: root

    property ShellScreen targetScreen: Quickshell.screens[0]

    function focusedScreen(): ShellScreen {
        return Quickshell.screens.find(s => s.name === Hypr.focusedMonitor?.name) ?? Quickshell.screens[0];
    }

    function updateScreen(): void {
        if (!dialog.visible)
            targetScreen = focusedScreen();
    }

    Component.onCompleted: targetScreen = focusedScreen()

    PolkitAgent {
        id: agent
    }

    PolkitDialog {
        id: dialog

        agent: agent
        screen: root.targetScreen
    }

    Connections {
        function onFocusedMonitorChanged(): void {
            root.updateScreen();
        }

        target: Hypr
    }

    Connections {
        function onScreensChanged(): void {
            if (!Quickshell.screens.includes(root.targetScreen))
                root.targetScreen = root.focusedScreen();
        }

        target: Quickshell
    }
}
