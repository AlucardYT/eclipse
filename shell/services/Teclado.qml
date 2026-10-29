pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.i18n

// Layouts do teclado (Nexus › Idioma e região › Teclado): vários padrões e o atalho pra trocar.
// Estado em ~/.config/caelestia/teclado.json; o Hyprland lê ~/.config/caelestia/hypr-teclado.lua
// (gerado aqui, carregado no hypr-user.lua com pcall(require, "hypr-teclado")) e aplica na hora via `hyprctl eval`.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string luaPath: `${home}/.config/caelestia/hypr-teclado.lua`

    // padrões oferecidos (layout + variante do xkb)
    readonly property var presets: [
        { layout: "br", variant: "abnt2", name: Tr.tr("Português (Brasil, ABNT2)") },
        { layout: "us", variant: "", name: Tr.tr("Inglês (EUA)") },
        { layout: "us", variant: "intl", name: Tr.tr("Inglês (EUA, internacional com acentos)") },
        { layout: "us", variant: "altgr-intl", name: Tr.tr("Inglês (EUA, internacional com AltGr)") },
        { layout: "pt", variant: "", name: Tr.tr("Português (Portugal)") },
        { layout: "es", variant: "", name: Tr.tr("Espanhol (Espanha)") },
        { layout: "latam", variant: "", name: Tr.tr("Espanhol (América Latina)") },
        { layout: "gb", variant: "", name: Tr.tr("Inglês (Reino Unido)") },
        { layout: "fr", variant: "", name: Tr.tr("Francês") },
        { layout: "de", variant: "", name: Tr.tr("Alemão") },
        { layout: "it", variant: "", name: Tr.tr("Italiano") },
        { layout: "ru", variant: "", name: Tr.tr("Russo") },
        { layout: "jp", variant: "", name: Tr.tr("Japonês") }
    ]


    // [{ layout, variant }]: o primeiro é o padrão ao iniciar
    readonly property alias layouts: adapter.layouts
    readonly property alias switchKey: adapter.switchKey
    // ABNT2: a tecla do ; (onde fica o / no teclado americano) digita / e ?, e a tecla /? digita ; e :
    readonly property alias abntSlash: adapter.abntSlash
    readonly property bool hasAbnt2: layouts.some(l => l.layout === "br" && l.variant === "abnt2")
    property string active: ""

    function nameFor(l: var): string {
        const p = presets.find(p => p.layout === l.layout && p.variant === (l.variant ?? ""));
        return p ? p.name : (l.variant ? `${l.layout} (${l.variant})` : l.layout);
    }

    function setLayouts(list: var): void {
        if (list.length === 0)
            return; // sempre fica pelo menos um
        adapter.layouts = list;
        apply();
    }

    function add(layout: string, variant: string): void {
        if (layouts.some(l => l.layout === layout && (l.variant ?? "") === variant))
            return;
        setLayouts([...layouts, { layout, variant }]);
    }

    function remove(index: int): void {
        setLayouts(layouts.filter((_, i) => i !== index));
    }

    function move(from: int, to: int): void {
        const list = [...layouts];
        list.splice(to, 0, list.splice(from, 1)[0]);
        setLayouts(list);
    }

    function setSwitchKey(option: string): void {
        adapter.switchKey = option;
        apply();
    }

    function setAbntSlash(on: bool): void {
        adapter.abntSlash = on;
        apply();
    }

    // layout de verdade pro xkb: o ABNT2 trocado vem do ~/.config/xkb/symbols/caelestia
    function xkb(l: var): var {
        if (abntSlash && l.layout === "br" && l.variant === "abnt2")
            return { layout: "caelestia", variant: "abnt2_barra" };
        return { layout: l.layout, variant: l.variant ?? "" };
    }

    function next(): void {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    function configLua(): string {
        const q = s => JSON.stringify(s);
        const xs = layouts.map(l => xkb(l));
        return `hl.config({ input = { kb_layout = ${q(xs.map(l => l.layout).join(","))}, `
            + `kb_variant = ${q(xs.map(l => l.variant).join(","))}, kb_options = ${q(switchKey)} } })`;
    }

    function apply(): void {
        // o arquivo do layout precisa existir antes do Hyprland carregar o keymap
        symbolsProc.running = true;
    }

    function applyConfig(): void {
        const lua = configLua();
        Quickshell.execDetached(["hyprctl", "eval", lua]);
        writeProc.content = "-- Gerado pelo Nexus › Idioma e região › Teclado. Não edite à mão: é sobrescrito ao salvar.\n" + lua + "\n";
        writeProc.running = true;
        readProc.running = true;
    }

    Process {
        id: symbolsProc

        command: ["sh", "-c", "mkdir -p \"$1\" && printf '%s' \"$2\" > \"$1/caelestia\"", "sh", `${root.home}/.config/xkb/symbols`, root.symbols]
        onExited: root.applyConfig()
    }

    readonly property string symbols: `// Gerado pelo Nexus › Teclado (Caelestia). Não edite à mão.
partial alphanumeric_keys
xkb_symbols "abnt2_barra" {
    include "br(abnt2)"
    name[Group1]="Português (Brasil, ABNT2, ; vira /)";
    key <AB10> { [ slash, question, degree, questiondown ] };
    key <AB11> { [ semicolon, colon, dead_belowdot, dead_abovedot ] };
};
`

    Process {
        id: writeProc

        property string content

        // grava num temporário, confere a sintaxe e só então troca o arquivo
        command: ["sh", "-c", "printf '%s' \"$1\" > \"$2.tmp\" && luac -p \"$2.tmp\" && mv \"$2.tmp\" \"$2\"", "sh", content, root.luaPath]
        onExited: code => {
            if (code !== 0)
                console.warn("teclado: hypr-teclado.lua não foi salvo (erro de sintaxe?)");
        }
    }

    // teclado principal: layout ativo e, na primeira vez, os layouts que já estão em uso
    Process {
        id: readProc

        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const kbs = JSON.parse(text).keyboards;
                    const kb = kbs.find(k => k.main) ?? kbs[0];
                    if (!kb)
                        return;
                    root.active = kb.active_keymap;
                    if (adapter.layouts.length === 0) {
                        const ls = kb.layout.split(","), vs = kb.variant.split(",");
                        adapter.layouts = ls.map((l, i) => l === "caelestia" ? { layout: "br", variant: "abnt2" } : { layout: l, variant: vs[i] ?? "" });
                    }
                } catch (e) {}
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            // "activelayout>>teclado,Nome do layout"
            if (event.name === "activelayout")
                root.active = event.data.split(",").slice(1).join(",");
        }
    }

    FileView {
        path: `${root.home}/.config/caelestia/teclado.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property var layouts: []
            property string switchKey: "grp:alt_shift_toggle"
            property bool abntSlash: false
        }
    }
}
