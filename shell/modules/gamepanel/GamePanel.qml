pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.components.misc
import qs.services
import qs.i18n

Singleton {
    id: root

    property bool open: false
    property bool closing: false
    property string screenName: ""
    property var targetTop: null
    readonly property var target: {
        const o = targetTop?.lastIpcObject;
        return o?.pid > 0 ? { pid: o.pid, cls: o.class ?? "", title: o.title || targetTop.title || "" } : null;
    }
    property var link: null
    property real lastGuide: 0

    readonly property var tiles: [
        { id: "modojogo", icon: "sports_esports", label: Tr.tr("Game mode") },
        { id: "desempenho", icon: "speed", label: Tr.tr("Performance"), win: true },
        { id: "musica", icon: "music_note", label: Tr.tr("Mini player"), win: true },
        { id: "relogio", icon: "schedule", label: Tr.tr("Clock"), win: true },
        { id: "gravar", icon: "radio_button_checked", label: Tr.tr("Record"), win: true },
        { id: "clipes", icon: "movie", label: Tr.tr("Clips"), win: true },
        { id: "gif", icon: "gif_box", label: Tr.tr("GIF"), win: true },
        { id: "mira", icon: "my_location", label: Tr.tr("Crosshair"), win: true },
        { id: "elo", icon: "smartphone", label: Tr.tr("Elo"), win: true }
    ]

    readonly property var windowDefs: ({
        elo: { title: Tr.tr("Elo · Device Link"), icon: "smartphone", fx: 0.04, fy: 0.02 },
        relogio: { title: Tr.tr("Clock"), icon: "schedule", fx: 0.04, fy: 0.43 },
        musica: { title: Tr.tr("Mini player"), icon: "music_note", fx: 0.04, fy: 0.79, expandable: true },
        desempenho: { title: Tr.tr("Performance"), icon: "speed", fx: 0.8, fy: 0.02 },
        gravar: { title: Tr.tr("Recording"), icon: "radio_button_checked", fx: 0.62, fy: 0.12 },
        gif: { title: Tr.tr("GIF"), icon: "gif_box", fx: 0.85, fy: 0.8, bare: true, expandable: true, centerAnchor: true },
        clipes: { title: Tr.tr("Clips"), icon: "movie", fx: 0.62, fy: 0.36 },
        mira: { title: Tr.tr("Crosshair"), icon: "my_location", fx: 0.62, fy: 0.56, expandable: true },
        mangohud: { title: Tr.tr("MangoHud overlay"), icon: "tune", fx: 0.3, fy: 0.12 }
    })

    readonly property var gameRegexes: (GamePanelConfig.games ?? []).map(r => {
        try {
            return new RegExp(r);
        } catch (e) {
            return null;
        }
    }).filter(r => r)
    readonly property var gameTop: Hypr.toplevels.values.find(t => root.isGame(t)) ?? null
    readonly property string gameName: gameTop ? (gameTop.title || gameTop.lastIpcObject?.class || "") : ""
    property int gamemodeGames: 0
    property string lastClass: ""

    Connections {
        target: Hyprland

        function onActiveToplevelChanged(): void {
            const t = Hyprland.activeToplevel;
            const c = t?.lastIpcObject?.class || t?.wayland?.appId || "";
            if (c && !/quickshell|eclipse/i.test(c))
                root.lastClass = c;
        }
    }
    readonly property bool gameRunning: !!gameTop || gamemodeGames > 0
    property alias dndByGame: autoState.dnd
    property alias clipsByGame: autoState.clips
    property bool wantClips: false

    FileView {
        path: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/eclipse-painel-auto.json`
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: autoState

            property bool dnd: false
            property bool clips: false
        }
    }

    Connections {
        target: Vice

        function onStatusUpdated(): void {
            if (!root.wantClips)
                return;
            root.wantClips = false;
            if (!Vice.running && root.gameRunning) {
                root.clipsByGame = true;
                Vice.start();
            }
        }
    }

    Component.onCompleted: {
        Hyprland.refreshToplevels();
        startupSettle.start();
    }

    Timer {
        id: startupSettle

        interval: 4000
        onTriggered: root.applyGameState(root.gameRunning)
    }

    function isGame(t: var): bool {
        const cls = t?.lastIpcObject?.class || t?.wayland?.appId || "";
        return cls !== "" && gameRegexes.some(r => r.test(cls));
    }

    onGameRunningChanged: gameSettle.restart()

    Timer {
        id: gameSettle

        interval: 1500
        onTriggered: root.applyGameState(root.gameRunning)
    }

    function applyGameState(running: bool): void {
        if (running) {
            if (GamePanelConfig.autoDnd && !Notifs.dnd) {
                Notifs.dnd = true;
                dndByGame = true;
            }
            if (GamePanelConfig.autoClips && !clipsByGame) {
                wantClips = true;
                Vice.refresh();
            }
        } else {
            wantClips = false;
            if (dndByGame) {
                Notifs.dnd = false;
                dndByGame = false;
            }
            if (clipsByGame) {
                clipsByGame = false;
                if (GamePanelConfig.stopClipsOnExit)
                    Vice.stop();
            }
        }
    }

    Process {
        running: true
        command: ["gdbus", "call", "--session", "--dest", "com.feralinteractive.GameMode", "--object-path", "/com/feralinteractive/GameMode", "--method", "com.feralinteractive.GameMode.ListGames"]
        stdout: StdioCollector {
            onStreamFinished: root.gamemodeGames = (text.match(/objectpath/g) ?? []).length
        }
    }

    Process {
        running: true
        command: ["gdbus", "monitor", "--session", "--dest", "com.feralinteractive.GameMode", "--object-path", "/com/feralinteractive/GameMode"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("GameRegistered"))
                    root.gamemodeGames++;
                else if (line.includes("GameUnregistered"))
                    root.gamemodeGames = Math.max(0, root.gamemodeGames - 1);
            }
        }
    }

    function toggle(): void {
        if (open)
            hide();
        else
            show();
    }

    function show(): void {
        if (open || !GamePanelConfig.enabled)
            return;
        targetTop = Hypr.activeToplevel;
        if (!targetTop?.lastIpcObject?.pid)
            Hyprland.refreshToplevels();
        if (!closing)
            screenName = Hypr.focusedMonitor?.name ?? "";
        closing = false;
        open = true;
    }

    function hide(): void {
        if (!open)
            return;
        closing = true;
        open = false;
    }

    function guide(): void {
        if (!GamePanelConfig.guideButton)
            return;
        const now = Date.now();
        if (now - lastGuide < 300)
            return;
        lastGuide = now;
        toggle();
    }

    function winOpen(id: string): bool {
        return !!GamePanelConfig.win(id).open;
    }

    function toggleWin(id: string): void {
        GamePanelConfig.setWin(id, { open: !winOpen(id) });
    }

    function tileOn(id: string): bool {
        if (id === "modojogo")
            return GameMode.enabled;
        if (id === "dnd")
            return Notifs.dnd;
        if (windowDefs[id])
            return winOpen(id);
        return GamePanelConfig.button(id);
    }

    function toggleTile(id: string): void {
        if (id === "modojogo")
            GameMode.enabled = !GameMode.enabled;
        else if (id === "dnd")
            Notifs.dnd = !Notifs.dnd;
        else if (windowDefs[id])
            toggleWin(id);
        else
            GamePanelConfig.setButton(id, !GamePanelConfig.button(id));
    }

    function killTarget(): void {
        const pid = target?.pid ?? 0;
        if (pid <= 1)
            return;
        if (link?.connected)
            link.send({ cmd: "kill", pid: pid, grace: 3000 });
        else
            Quickshell.execDetached(["sh", "-c", 'kill -TERM "$1" || exit; for i in 1 2 3 4 5 6; do sleep .5; kill -0 "$1" 2>/dev/null || exit; done; kill -KILL "$1"', "sh", String(pid)]);
        targetTop = null;
        hide();
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "painel"
        description: "Abrir/fechar o painel de jogo"
        onPressed: root.toggle()
    }

    IpcHandler {
        target: "painel"

        function toggle(): void {
            root.toggle();
        }

        function open(): void {
            root.show();
        }

        function close(): void {
            root.hide();
        }

        function guide(): void {
            root.guide();
        }

        function isOpen(): bool {
            return root.open;
        }

        function status(): string {
            return JSON.stringify({ open: root.open, target: root.target, pinned: GamePanelConfig.pinnedIds });
        }

        function get(key: string): string {
            const keys = ["enabled", "dim", "metricsInterval", "guideButton", "buttons", "windows", "gifs", "gifIndex", "gifScale"];
            if (!key) {
                const all = {};
                for (const k of keys)
                    all[k] = GamePanelConfig[k];
                return JSON.stringify(all);
            }
            return keys.includes(key) ? JSON.stringify(GamePanelConfig[key]) : "erro: chave desconhecida";
        }

        function set(key: string, value: string): string {
            const keys = ["enabled", "dim", "metricsInterval", "guideButton", "buttons", "windows", "gifs", "gifIndex", "gifScale"];
            if (!keys.includes(key))
                return "erro: chave desconhecida";
            let v;
            try {
                v = JSON.parse(value);
            } catch (e) {
                v = value;
            }
            GamePanelConfig[key] = v;
            return "ok";
        }

        function window(id: string, action: string): string {
            if (!root.windowDefs[id])
                return "erro: janela desconhecida";
            if (action === "toggle")
                root.toggleWin(id);
            else if (action === "open" || action === "close")
                GamePanelConfig.setWin(id, { open: action === "open" });
            else if (action === "pin" || action === "unpin")
                GamePanelConfig.setWin(id, { pinned: action === "pin" });
            else
                return "erro: ação desconhecida";
            return "ok";
        }

        function resetPositions(): void {
            GamePanelConfig.resetPositions();
        }
    }
}
