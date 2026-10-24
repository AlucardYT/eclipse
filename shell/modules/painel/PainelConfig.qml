pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Config do painel de jogo: ~/.config/caelestia/painel.json (o Nexus e o `qs ipc` mexem aqui).
// Objetos (buttons/windows) são trocados inteiros para o JsonAdapter perceber e salvar.
Singleton {
    id: root

    property alias enabled: adapter.enabled
    // escurecimento do jogo com o painel aberto (0–1)
    property alias dim: adapter.dim
    property alias metricsInterval: adapter.metricsInterval
    property alias guideButton: adapter.guideButton
    // estado dos botões sem janela própria: { id: bool }
    property alias buttons: adapter.buttons
    // { id: { x, y, open, pinned } } (x/y ausentes = posição padrão)
    property alias windows: adapter.windows
    // GIFs da janela GIF (URLs ou caminhos), o atual e o tamanho (escala do original)
    property alias gifs: adapter.gifs
    property alias gifIndex: adapter.gifIndex
    property alias gifScale: adapter.gifScale
    // Jogos: regex da classe da janela (lista editável no Nexus)
    property alias games: adapter.games
    // Com um jogo aberto: Não perturbe e clipes (Vice) ligam sozinhos
    property alias autoDnd: adapter.autoDnd
    property alias autoClips: adapter.autoClips
    property alias stopClipsOnExit: adapter.stopClipsOnExit
    // Mira: { style, color, size, thickness, gap, outline }
    property alias mira: adapter.mira
    // Aparência do HUD do MangoHud (o hook hooks.d/mangohud junta com as cores do wallpaper)
    property alias mangohud: adapter.mangohud

    function setMira(patch: var): void {
        mira = Object.assign({}, mira, patch);
    }

    function setMangohud(patch: var): void {
        mangohud = Object.assign({}, mangohud, patch);
    }

    readonly property var pinnedIds: Object.keys(windows).filter(id => windows[id].open && windows[id].pinned)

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

        path: `${Quickshell.env("HOME")}/.config/caelestia/painel.json`
        watchChanges: true
        onFileChanged: reload()
        // junta mudanças seguidas (sliders) numa escrita só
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
