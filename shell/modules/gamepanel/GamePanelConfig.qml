pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias enabled: adapter.enabled
    property alias dim: adapter.dim
    property alias metricsInterval: adapter.metricsInterval
    property alias guideButton: adapter.guideButton
    property alias buttons: adapter.buttons
    property alias windows: adapter.windows
    property alias gifs: adapter.gifs
    property alias gifIndex: adapter.gifIndex
    property alias gifScale: adapter.gifScale
    property alias games: adapter.games
    property alias autoDnd: adapter.autoDnd
    property alias autoClips: adapter.autoClips
    property alias stopClipsOnExit: adapter.stopClipsOnExit
    property alias crosshair: adapter.mira
    property alias mangohud: adapter.mangohud

    readonly property var pinnedIds: Object.keys(windows).filter(id => windows[id].open && windows[id].pinned)

    function setCrosshair(patch: var): void {
        crosshair = Object.assign({}, crosshair, patch);
    }

    function setMangohud(patch: var): void {
        mangohud = Object.assign({}, mangohud, patch);
    }

    function win(id: string): var {
        return windows[id] ?? {};
    }

    function setWin(id: string, patch: var): void {
        const w = Object.assign({}, windows);
        w[id] = Object.assign({}, w[id] ?? {}, patch);
        windows = w;
    }

    function button(id: string): bool {
        return !!buttons[id];
    }

    function setButton(id: string, on: bool): void {
        const b = Object.assign({}, buttons);
        b[id] = on;
        buttons = b;
    }

    function resetPositions(): void {
        const w = {};
        for (const id of Object.keys(windows))
            w[id] = { open: !!windows[id].open, pinned: !!windows[id].pinned, expanded: !!windows[id].expanded };
        windows = w;
    }

    Timer {
        id: saveTimer

        interval: 300
        onTriggered: file.writeAdapter()
    }

    FileView {
        id: file

        path: `${Quickshell.env("HOME")}/.config/eclipse/painel.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool enabled: true
            property real dim: 0.55
            property int metricsInterval: 500
            property bool guideButton: true
            property var buttons: ({})
            property var windows: ({})
            property var gifs: ["https://media.tenor.com/H5U5bJzj3oAAAAAi/kukuru.gif"]
            property int gifIndex: 0
            property real gifScale: 0.5
            property var games: ["^org\\.vinegarhq\\.Sober$", "^Minecraft", "^steam_app_\\d+$", "\\.exe$", "^gamescope$"]
            property bool autoDnd: true
            property bool autoClips: true
            property bool stopClipsOnExit: true
            property var mira: ({ style: "cruz", color: "#00ff66", size: 20, thickness: 2, gap: 4, outline: true })
            property var mangohud: ({ show: true, position: "top-left", fontSize: 18, alpha: 0.6, horizontal: true, fps: true, frametime: true, cpu: true, gpu: true, temps: true, ram: true, vram: false })
        }
    }
}
