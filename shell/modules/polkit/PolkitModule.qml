pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Polkit 0.1
import qs.components
import qs.services

Scope {
    id: root

    property ShellScreen targetScreen: Quickshell.screens[0]

    Component.onCompleted: targetScreen = focusedScreen()

    function focusedScreen(): ShellScreen {
        return Quickshell.screens.find(s => s.name === Hypr.focusedMonitor?.name) ?? Quickshell.screens[0];
    }

    function updateScreen(): void {
        if (!dialog.visible)
            targetScreen = focusedScreen();
    }

    PolkitAgent {
        id: agent
    }

    PolkitDialog {
        id: dialog

        agent: agent
        screen: root.targetScreen
    }

    Connections {
        target: Hypr

        function onFocusedMonitorChanged(): void {
            root.updateScreen();
        }
    }

    Connections {
        target: Quickshell

        function onScreensChanged(): void {
            if (!Quickshell.screens.includes(root.targetScreen))
                root.targetScreen = root.focusedScreen();
        }
    }
}
