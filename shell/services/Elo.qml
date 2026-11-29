pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string appId: "io.github.alucky.Elo"

    property bool running: false
    property bool connected: false
    property var device: null
    property bool mirroring: false
    property var notifs: []
    property var pairing: []
    property var server: null
    property var devices: []
    property var transfers: []
    property var media: ({ active: false })
    property var caps: []
    property var camera: ({ on: false })
    property var mic: ({ on: false })

    readonly property bool cameraOn: !!camera?.on
    readonly property bool cameraStarting: !!camera?.starting
    readonly property bool micOn: !!mic?.on
    readonly property bool micStarting: !!mic?.starting

    readonly property string name: device?.name ?? ""
    readonly property string model: device?.model ?? ""
    readonly property var battery: device?.battery ?? null
    readonly property bool charging: !!device?.charging
    readonly property string wallpaper: device?.wall_path ? `${device.wall_path}?v=${device.wall}` : ""
    readonly property string route: device?.route ?? ""

    function action(name: string, param): void {
        const cmd = ["gapplication", "action", appId, name];
        if (param !== undefined && param !== null && param !== "")
            cmd.push(String(param));
        Quickshell.execDetached(cmd);
    }

    function pickFiles(): void {
        action("pick-files");
    }

    function mirror(): void {
        action("mirror");
    }

    function open(): void {
        if (Hypr.toplevels.values.some(t => (t.wayland?.appId || t.lastIpcObject?.class) === appId)) {
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "class:${appId}" })` : `focuswindow class:${appId}`);
            return;
        }
        if (running)
            action("show");
        else
            Quickshell.execDetached(["elo"]);
    }

    signal appRequested

    function openApp(): void {
        if (!running)
            start();
        appRequested();
    }

    function start(): void {
        Quickshell.execDetached(["systemctl", "--user", "start", "elo"]);
    }

    function dismiss(key: string): void {
        action("dismiss", `'${String(key).replace(/\\/g, "\\\\").replace(/'/g, "\\'")}'`);
    }

    function acceptPairing(id: string): void {
        action("pair-accept", `'${id}'`);
    }

    function rejectPairing(id: string): void {
        action("pair-reject", `'${id}'`);
    }

    function dismissAll(): void {
        action("dismiss-all");
    }

    function forget(id: string): void {
        action("forget", `'${String(id).replace(/\\/g, "\\\\").replace(/'/g, "\\'")}'`);
    }

    function mediaCmd(a: string): void {
        action("media", `'${a}'`);
    }

    function wallToPhone(): void {
        action("wall-to-phone");
    }

    function sendClip(): void {
        action("send-clip");
    }

    function setCamera(on: bool): void {
        action("camera", on ? "'start'" : "'stop'");
    }

    function cameraFacing(f: string): void {
        action("camera-facing", `'${f}'`);
    }

    function setMic(on: bool): void {
        action("mic", on ? "'start'" : "'stop'");
    }

    function mirrorStop(): void {
        action("mirror-stop", "''");
    }

    function ring(): void {
        action("ring", "''");
    }

    function pairQr(): void {
        action("pair-qr");
    }

    function cancelTransfer(id): void {
        action("cancel-transfer", `'${id}'`);
    }

    FileView {
        path: `${Quickshell.env("XDG_RUNTIME_DIR")}/elo/state.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.running = !!d.running;
                root.connected = !!d.connected;
                root.device = d.device ?? null;
                root.mirroring = !!d.mirroring;
                root.notifs = d.notifs ?? [];
                root.pairing = d.pairing ?? [];
                root.server = d.server ?? null;
                root.devices = d.devices ?? [];
                root.transfers = d.transfers ?? [];
                root.media = d.media ?? { active: false };
                root.caps = d.caps ?? [];
                root.camera = d.camera ?? { on: false };
                root.mic = d.mic ?? { on: false };
            } catch (e) {}
        }
        onLoadFailed: {
            root.running = false;
            root.connected = false;
            root.device = null;
            root.notifs = [];
            root.pairing = [];
            root.transfers = [];
            root.camera = { on: false };
            root.mic = { on: false };
        }
    }

    IpcHandler {
        target: "elo"

        function open(): void {
            root.open();
        }

        function app(): void {
            root.openApp();
        }
    }
}
