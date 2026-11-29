pragma Singleton

import QtQuick
import QtCore
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Io
import Eclipse
import Eclipse.Config

import qs.services
import qs.utils

Singleton {
    id: root

    FileView {
        id: pauserStore

        path: `${Paths.state}/wallpaper/pauser.json`
        printErrors: false
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: pauserAdapter

            property bool manualPause: false
            property bool pauseOnBattery: false
            property bool pauseOnWindowOverlap: true
            property string hwDecoder: "auto"
        }
    }

    Process {
        id: restartShellProc
    }

    property alias manualPause: pauserAdapter.manualPause
    property alias pauseOnBattery: pauserAdapter.pauseOnBattery
    property alias pauseOnWindowOverlap: pauserAdapter.pauseOnWindowOverlap
    property alias hwDecoder: pauserAdapter.hwDecoder
    property bool paused: false
    property string pauseReason: "None"

    readonly property bool cfgVideoPaused: GlobalConfig.background.videoWallpaperPaused
    readonly property bool cfgTransparency: GlobalConfig.utilities.toasts.transparency

    function persist(): void {
        pauserStore.writeAdapter();
    }

    function setHwDecoder(v: string): void {
        if (v === pauserAdapter.hwDecoder)
            return;

        pauserAdapter.hwDecoder = v;
        root.persist();
        restartShellProc.command = ["sh", "-c", "nohup sh -c 'sleep 1 && eclipse shell -d' >/dev/null 2>&1 & sleep 0.5 && eclipse shell -k"];
        restartShellProc.running = true;
    }

    function recalculate() {
        let newPaused = false;
        let reason = "None";

        if (root.cfgVideoPaused || manualPause) {
            newPaused = true;
            reason = "Manual / Config Pause";
        } else if (pauseOnBattery && UPower.onBattery) {
            newPaused = true;
            reason = "Battery";
        } else if (pauseOnWindowOverlap) {
            const monitor = Hyprland.focusedMonitor;
            const ws = monitor && monitor.activeWorkspace ? monitor.activeWorkspace : Hyprland.focusedWorkspace;

            if (ws) {
                const toplevels = ws.toplevels.values;

                if (toplevels.length >= 2) {
                    newPaused = true;
                    reason = "2+ windows (" + toplevels.length + " total)";
                } else {
                    if (monitor) {
                        const screen = Quickshell.screens.find(s => s.name === monitor.name);
                        if (screen) {
                            const screenArea = screen.width * screen.height;
                            if (screenArea > 0) {
                                const threshold = screenArea * 0.7;
                                for (const t of toplevels) {
                                    const size = t.lastIpcObject?.size;
                                    if (size && size.length >= 2 && size[0] * size[1] >= threshold) {
                                        newPaused = true;
                                        reason = "70% area rule by: " + (t.lastIpcObject?.title ?? "Unknown") + " (" + size[0] + "x" + size[1] + ")";
                                        break;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        paused = newPaused;
        root.pauseReason = reason;
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() {
            root.recalculate();
        }
        function onFocusedMonitorChanged() {
            root.recalculate();
        }
        function onRawEvent(event) {
            const n = event.name;
            if (n.startsWith("workspace") || n.startsWith("activewindow") || n.startsWith("createworkspace") || n.startsWith("destroyworkspace") || ["fullscreen", "changefloatingmode", "minimize", "movewindow", "openwindow", "closewindow", "moveworkspace", "focusedmon"].includes(n)) {
                recalcTimer.restart();
            }
        }
    }

    Connections {
        target: UPower
        function onOnBatteryChanged() {
            recalcTimer.restart();
        }
    }

    Timer {
        id: recalcTimer
        interval: 50
        onTriggered: root.recalculate()
    }

    Timer {
        id: startupTimer
        interval: 1000
        repeat: true
        running: true
        property int attempts: 0
        onTriggered: {
            root.recalculate();
            attempts++;
            if (attempts >= 5) {
                running = false;
            }
        }
    }

    onManualPauseChanged: {
        pauserStore.writeAdapter();
        recalculate();
    }

    onPauseOnBatteryChanged: {
        pauserStore.writeAdapter();
        recalculate();
    }

    onPauseOnWindowOverlapChanged: {
        pauserStore.writeAdapter();
        recalculate();
    }

    Component.onCompleted: {
        CUtils.mkdirp(Paths.state + "/wallpaper");
        CUtils.mkdirp(Paths.cache);
        recalculate();
    }
}
