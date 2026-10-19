pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Ponte com o Elo (~/Projetos/elo): o app grava um resumo em $XDG_RUNTIME_DIR/elo/state.json
// e recebe comandos como ações do GApplication (gapplication action io.github.alucky.Elo ...).
Singleton {
    id: root

    readonly property string appId: "io.github.alucky.Elo"

    property bool running: false
    property bool connected: false
    property var device: null
    property bool mirroring: false
    property var notifs: []
    // pedidos de pareamento abertos: [{ id, name, model, code }]
    property var pairing: []
    // { name, ips, port } do PC e celulares já pareados [{ name, model, last_seen, online }]
    property var server: null
    property var devices: []

    readonly property string name: device?.name ?? ""
    readonly property string model: device?.model ?? ""
    readonly property var battery: device?.battery ?? null
    readonly property bool charging: !!device?.charging
    readonly property string wallpaper: device?.wall_path ? `${device.wall_path}?v=${device.wall}` : ""

    function action(name: string, param: string): void {
        const cmd = ["gapplication", "action", appId, name];
        if (param !== undefined && param !== "")
            cmd.push(param);
        Quickshell.execDetached(cmd);
    }

    function pickFiles(): void {
        action("pick-files");
    }

    function mirror(): void {
        action("mirror");
    }

    function open(): void {
        if (running)
            action("show");
        else
            Quickshell.execDetached(["elo"]);
    }

    function start(): void {
        Quickshell.execDetached(["systemctl", "--user", "start", "elo"]);
    }

    function dismiss(key: string): void {
        // GVariant de texto: aspas simples escapadas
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
            } catch (e) {}
        }
        onLoadFailed: {
            root.running = false;
            root.connected = false;
            root.device = null;
            root.notifs = [];
            root.pairing = [];
        }
    }
}
