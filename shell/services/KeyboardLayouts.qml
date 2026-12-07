pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.i18n

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string luaPath: `${home}/.config/eclipse/hypr-teclado.lua`

    readonly property var presets: [
        { layout: "br", variant: "abnt2", name: Tr.tr("Portuguese (Brazil, ABNT2)") },
        { layout: "us", variant: "", name: Tr.tr("English (US)") },
        { layout: "us", variant: "intl", name: Tr.tr("English (US, international with dead keys)") },
        { layout: "us", variant: "altgr-intl", name: Tr.tr("English (US, international with AltGr)") },
        { layout: "pt", variant: "", name: Tr.tr("Portuguese (Portugal)") },
        { layout: "es", variant: "", name: Tr.tr("Spanish (Spain)") },
        { layout: "latam", variant: "", name: Tr.tr("Spanish (Latin America)") },
        { layout: "gb", variant: "", name: Tr.tr("English (UK)") },
        { layout: "fr", variant: "", name: Tr.tr("French") },
        { layout: "de", variant: "", name: Tr.tr("German") },
        { layout: "it", variant: "", name: Tr.tr("Italian") },
        { layout: "ru", variant: "", name: Tr.tr("Russian") },
        { layout: "jp", variant: "", name: Tr.tr("Japanese") }
    ]

    readonly property alias layouts: adapter.layouts
    readonly property alias switchKey: adapter.switchKey
    property string active: ""

    function nameFor(l: var): string {
        const p = presets.find(p => p.layout === l.layout && p.variant === (l.variant ?? ""));
        return p ? p.name : (l.variant ? `${l.layout} (${l.variant})` : l.layout);
    }

    function setLayouts(list: var): void {
        if (list.length === 0)
            return;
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

    function next(): void {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]);
    }

    function configLua(): string {
        const q = s => JSON.stringify(s);
        return `hl.config({ input = { kb_layout = ${q(layouts.map(l => l.layout).join(","))}, `
            + `kb_variant = ${q(layouts.map(l => l.variant ?? "").join(","))}, kb_options = ${q(switchKey)} } })`;
    }

    function apply(): void {
        const lua = configLua();
        Quickshell.execDetached(["hyprctl", "eval", lua]);
        writeProc.content = "-- Gerado por Configurações › Sistema › Idioma e região › Teclado. Não edite à mão: é sobrescrito ao salvar.\n" + lua + "\n";
        writeProc.running = true;
        readProc.running = true;
    }

    Process {
        id: writeProc

        property string content

        command: ["sh", "-c", "printf '%s' \"$1\" > \"$2.tmp\" && luac -p \"$2.tmp\" && mv \"$2.tmp\" \"$2\"", "sh", content, root.luaPath]
        onExited: code => {
            if (code !== 0)
                console.warn("KeyboardLayouts: hypr-teclado.lua wasn't saved (syntax error?)");
        }
    }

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
                        adapter.layouts = ls.map((l, i) => ({ layout: l, variant: vs[i] ?? "" }));
                    }
                } catch (e) {}
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "activelayout")
                root.active = event.data.split(",").slice(1).join(",");
        }
    }

    FileView {
        path: `${root.home}/.config/eclipse/teclado.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property var layouts: []
            property string switchKey: "grp:alt_shift_toggle"
        }
    }
}
