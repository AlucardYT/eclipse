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
    // [{ id, name, model, last_seen, online, current, battery, wall_path, wall }]
    property var devices: []
    // transferências em andamento: [{ id, name, dir: "up"|"down", size, frac, state }]
    property var transfers: []
    // o que toca no celular: { active, app, title, artist, playing, art_path, art_stamp }
    property var media: ({ active: false })
    // recursos do app do celular (mic, ring, ...), webcam e microfone do celular no PC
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

    // Sem tipo no param: com "param: string" o QML transformava o argumento ausente em
    // "undefined", o gapplication recusava a ação e nenhum botão funcionava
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
        // Janela já aberta (talvez em outro workspace): o present() do GTK sem token de ativação
        // não traz ela pra frente no Hyprland, então foca direto pelo compositor
        if (Hypr.toplevels.values.some(t => (t.wayland?.appId || t.lastIpcObject?.class) === appId)) {
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "class:${appId}" })` : `focuswindow class:${appId}`);
            return;
        }
        if (running)
            action("show");
        else
            Quickshell.execDetached(["elo"]);
    }

    // janela nova do Elo (Quickshell); a do GTK continua em open()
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

    // esquece o celular (funciona mesmo com ele desconectado)
    function forget(id: string): void {
        action("forget", `'${String(id).replace(/\\/g, "\\\\").replace(/'/g, "\\'")}'`);
    }

    // controla o player do celular: play_pause, next, prev, vol_up, vol_down
    function mediaCmd(a: string): void {
        action("media", `'${a}'`);
    }

    // manda o papel de parede do PC para o celular
    function wallToPhone(): void {
        action("wall-to-phone");
    }

    function sendClip(): void {
        action("send-clip");
    }

    function setCamera(on: bool): void {
        action("camera", on ? "'start'" : "'stop'");
    }

    // front | back | flip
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

    // qs -c eclipse ipc call elo open
    IpcHandler {
        target: "elo"

        function open(): void {
            root.open();
        }

        // app novo do Elo dentro do shell (modules/elo)
        function app(): void {
            root.openApp();
        }
    }
}
