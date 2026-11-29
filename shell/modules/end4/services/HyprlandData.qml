pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.modules.end4.common

Singleton {
    id: root

    property var windowList: []
    property var monitors: []

    readonly property bool clientsWanted: Config.options?.background?.parallax?.enableWorkspace ?? false

    function updateMonitors(): void {
        monitorsDebounce.restart();
    }

    function updateWindowList(): void {
        if (root.clientsWanted)
            clientsDebounce.restart();
    }

    onClientsWantedChanged: clientsWanted ? updateWindowList() : (windowList = [])

    Component.onCompleted: {
        getMonitors.running = true;
        if (root.clientsWanted)
            getClients.running = true;
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            const n = event.name;
            if (n === "monitoradded" || n === "monitorremoved" || n === "configreloaded" || n === "openlayer" || n === "closelayer")
                root.updateMonitors();
            if (n === "openwindow" || n === "closewindow" || n === "movewindow" || n === "moveworkspace")
                root.updateWindowList();
        }
    }

    Timer {
        id: monitorsDebounce

        interval: 300
        onTriggered: getMonitors.running = true
    }

    Timer {
        id: clientsDebounce

        interval: 300
        onTriggered: getClients.running = true
    }

    Process {
        id: getClients

        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.windowList = JSON.parse(text);
                } catch (e) {
                    console.warn("end4 HyprlandData: clients inválido:", e);
                }
            }
        }
    }

    Process {
        id: getMonitors

        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    if (JSON.stringify(parsed.map(m => [m.name, m.reserved])) !== JSON.stringify(root.monitors.map(m => [m.name, m.reserved])))
                        root.monitors = parsed;
                } catch (e) {
                    console.warn("end4 HyprlandData: monitors inválido:", e);
                }
            }
        }
    }
}
