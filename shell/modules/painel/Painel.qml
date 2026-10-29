pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.components.misc
import qs.services
import qs.i18n

// Painel de jogo (Super+G / Guide do controle). Este singleton é a única parte sempre viva:
// atalho, IPC e estado. A interface (PainelRoot) só carrega com o painel aberto ou algo fixado.
Singleton {
    id: root

    property bool open: false
    // fechando: o overlay continua vivo até a animação de saída terminar
    property bool closing: false
    property string screenName: ""
    // janela focada quando o painel abriu e o resumo dela: { pid, cls, title }
    property var targetTop: null
    readonly property var target: {
        const o = targetTop?.lastIpcObject;
        return o?.pid > 0 ? { pid: o.pid, cls: o.class ?? "", title: o.title || targetTop.title || "" } : null;
    }
    // link do overlay com o daemon (para encerrar o jogo); null com o painel fechado
    property var link: null
    property real lastGuide: 0

    // Botões do dock (Não perturbe fica na barra do topo). win = abre uma janela
    readonly property var tiles: [
        { id: "modojogo", icon: "sports_esports", label: Tr.tr("Modo jogo") },
        { id: "desempenho", icon: "speed", label: Tr.tr("Desempenho"), win: true },
        { id: "musica", icon: "music_note", label: Tr.tr("Mini player"), win: true },
        { id: "relogio", icon: "schedule", label: Tr.tr("Relógio"), win: true },
        { id: "gravar", icon: "radio_button_checked", label: Tr.tr("Gravar"), win: true },
        { id: "clipes", icon: "movie", label: Tr.tr("Clipes"), win: true },
        { id: "gif", icon: "gif_box", label: Tr.tr("GIF"), win: true },
        { id: "mira", icon: "my_location", label: Tr.tr("Mira"), win: true },
        { id: "elo", icon: "smartphone", label: Tr.tr("Elo"), win: true }
    ]

    // Janelas: título, ícone e posição padrão (fração da tela) até o usuário arrastar.
    // bare = sem fundo nem barra quando fixada (o GIF fica solto em cima do jogo, como no end-4)
    // expandable = setinha na barra que mostra/esconde as configurações da janela
    readonly property var windowDefs: ({
        elo: { title: Tr.tr("Elo · Device Link"), icon: "smartphone", fx: 0.04, fy: 0.02 },
        relogio: { title: Tr.tr("Relógio"), icon: "schedule", fx: 0.04, fy: 0.43 },
        musica: { title: Tr.tr("Mini player"), icon: "music_note", fx: 0.04, fy: 0.79, expandable: true },
        desempenho: { title: Tr.tr("Desempenho"), icon: "speed", fx: 0.8, fy: 0.02 },
        gravar: { title: Tr.tr("Gravação"), icon: "radio_button_checked", fx: 0.62, fy: 0.12 },
        gif: { title: Tr.tr("GIF"), icon: "gif_box", fx: 0.85, fy: 0.8, bare: true, expandable: true, centerAnchor: true },
        clipes: { title: Tr.tr("Clipes"), icon: "movie", fx: 0.62, fy: 0.36 },
        mira: { title: Tr.tr("Mira"), icon: "my_location", fx: 0.62, fy: 0.56, expandable: true },
        mangohud: { title: Tr.tr("Overlay do MangoHud"), icon: "tune", fx: 0.3, fy: 0.12 }
    })

    // ---------- jogo aberto (lista de apps do Nexus + jogos registrados no gamemode) ----------
    // Tudo por evento: a lista de janelas do Hyprland e os sinais D-Bus do gamemode.
    readonly property var gameRegexes: (PainelConfig.games ?? []).map(r => {
        try {
            return new RegExp(r);
        } catch (e) {
            return null;
        }
    }).filter(r => r)
    readonly property var gameTop: Hypr.toplevels.values.find(t => root.isGame(t)) ?? null
    readonly property string gameName: gameTop ? (gameTop.title || gameTop.lastIpcObject?.class || "") : ""
    property int gamemodeGames: 0
    // classe do último app focado fora do shell (para o Nexus adicionar o jogo à lista)
    property string lastClass: ""

    Connections {
        target: Hyprland

        function onActiveToplevelChanged(): void {
            const t = Hyprland.activeToplevel;
            const c = t?.lastIpcObject?.class || t?.wayland?.appId || "";
            if (c && !/quickshell|caelestia/i.test(c))
                root.lastClass = c;
        }
    }
    readonly property bool gameRunning: !!gameTop || gamemodeGames > 0
    // o que o painel ligou sozinho (para desligar só isso quando o jogo fechar). Fica num
    // arquivo da sessão: antes vivia só na memória, então reiniciar o shell com o jogo
    // aberto fazia o Vice (≈13% de CPU, gravando a tela) e o Não perturbe ficarem ligados
    // pra sempre depois que o jogo fechava.
    property alias dndByGame: autoState.dnd
    property alias clipsByGame: autoState.clips
    property bool wantClips: false

    FileView {
        path: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/caelestia-painel-auto.json`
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

    // depois de reiniciar o shell a classe das janelas (lastIpcObject) vem vazia até um refresh.
    // Depois disso, reconcilia o que ficou ligado de antes (jogo fechou com o shell reiniciando).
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

    // espera 1,5 s: janelas que piscam (launcher, tela de carregamento) não ligam/desligam nada
    onGameRunningChanged: gameSettle.restart()

    Timer {
        id: gameSettle

        interval: 1500
        onTriggered: root.applyGameState(root.gameRunning)
    }

    function applyGameState(running: bool): void {
        if (running) {
            if (PainelConfig.autoDnd && !Notifs.dnd) {
                Notifs.dnd = true;
                dndByGame = true;
            }
            // só liga (e depois desliga) o Vice se ele já não estava rodando
            if (PainelConfig.autoClips && !clipsByGame) {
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
                if (PainelConfig.stopClipsOnExit)
                    Vice.stop();
            }
        }
    }

    // gamemode: conta os jogos registrados (ListGames no início, depois só sinais)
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
        if (open || !PainelConfig.enabled)
            return;
        targetTop = Hypr.activeToplevel;
        // depois de reiniciar o shell o lastIpcObject vem vazio até um refresh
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

    // Guide do controle: chega pelo daemon (socket ou IPC) e às vezes pelos dois links
    function guide(): void {
        if (!PainelConfig.guideButton)
            return;
        const now = Date.now();
        if (now - lastGuide < 300)
            return;
        lastGuide = now;
        toggle();
    }

    function winOpen(id: string): bool {
        return !!PainelConfig.win(id).open;
    }

    function toggleWin(id: string): void {
        PainelConfig.setWin(id, { open: !winOpen(id) });
    }

    function tileOn(id: string): bool {
        if (id === "modojogo")
            return GameMode.enabled;
        if (id === "dnd")
            return Notifs.dnd;
        if (windowDefs[id])
            return winOpen(id);
        return PainelConfig.button(id);
    }

    function toggleTile(id: string): void {
        if (id === "modojogo")
            GameMode.enabled = !GameMode.enabled;
        else if (id === "dnd")
            Notifs.dnd = !Notifs.dnd;
        else if (windowDefs[id])
            toggleWin(id);
        else
            PainelConfig.setButton(id, !PainelConfig.button(id));
    }

    // SIGTERM e, se não sair em 3 s, SIGKILL (pelo daemon; sem ele, pelo shell)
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

    // Super+G: hl.dsp.global("caelestia:painel") — mais rápido que `qs ipc`
    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "painel"
        description: "Abrir/fechar o painel de jogo"
        onPressed: root.toggle()
    }

    // qs -c caelestia ipc call painel <função> ...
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

        // estado resumido em JSON (para o Nexus/scripts)
        function status(): string {
            return JSON.stringify({ open: root.open, target: root.target, pinned: PainelConfig.pinnedIds });
        }

        // get "" = config inteira; get dim / get windows ...
        function get(key: string): string {
            const keys = ["enabled", "dim", "metricsInterval", "guideButton", "buttons", "windows", "gifs", "gifIndex", "gifScale"];
            if (!key) {
                const all = {};
                for (const k of keys)
                    all[k] = PainelConfig[k];
                return JSON.stringify(all);
            }
            return keys.includes(key) ? JSON.stringify(PainelConfig[key]) : "erro: chave desconhecida";
        }

        // set dim 0.4 / set enabled false (valor em JSON; texto solto também vale)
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
            PainelConfig[key] = v;
            return "ok";
        }

        // window <id> open|close|toggle|pin|unpin
        function window(id: string, action: string): string {
            if (!root.windowDefs[id])
                return "erro: janela desconhecida";
            if (action === "toggle")
                root.toggleWin(id);
            else if (action === "open" || action === "close")
                PainelConfig.setWin(id, { open: action === "open" });
            else if (action === "pin" || action === "unpin")
                PainelConfig.setWin(id, { pinned: action === "pin" });
            else
                return "erro: ação desconhecida";
            return "ok";
        }

        function resetPositions(): void {
            PainelConfig.resetPositions();
        }
    }
}
