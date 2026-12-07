pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.services
import qs.i18n

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string config: `${home}/.config/eclipse`
    readonly property string pasta: `${config}/presets`
    readonly property var arquivos: ({
            "shell.json": `${config}/shell.json`,
            "shell-tokens.json": `${config}/shell-tokens.json`,
            "extras.json": `${config}/extras.json`,
            "dock.json": `${config}/dock.json`,
            "opcoes.json": `${config}/opcoes.json`,
            "widgets.json": `${config}/widgets.json`,
            "widgets-ii.json": `${config}/widgets-ii.json`,
            "elements.json": `${config}/elements.json`,
            "relogio-end4.json": `${home}/.config/illogical-impulse/config.json`
        })
    readonly property string idAnterior: "_anterior"

    property var lista: []
    readonly property var visibleList: lista.filter(p => p.id !== idAnterior)
    readonly property bool temAnterior: lista.some(p => p.id === idAnterior)
    property string atual: ""
    property int revision: 0

    property var _queue: []
    readonly property bool occupied: _queue.length > 0

    Component.onCompleted: refresh()

    function refresh(): void {
        let ids = [];
        try {
            if (CUtils.fileExists(`${pasta}/indice.json`))
                ids = JSON.parse(CUtils.readFile(`${pasta}/indice.json`) || "[]");
        } catch (e) {
            ids = [];
        }
        const out = [];
        for (const id of ids) {
            try {
                const p = JSON.parse(CUtils.readFile(`${pasta}/${id}/preset.json`));
                p.id = id;
                p.previa = CUtils.fileExists(`${pasta}/${id}/previa.jpg`) ? `file://${pasta}/${id}/previa.jpg` : "";
                out.push(p);
            } catch (e) {
                console.warn("Presets: skipped unreadable preset:", id);
            }
        }
        lista = out;
        try {
            atual = JSON.parse(CUtils.readFile(`${pasta}/atual.json`) || "{}").id ?? atual;
        } catch (e) {}
    }

    function _writeIndex(ids: var): void {
        CUtils.mkdirp(pasta);
        CUtils.writeFile(`${pasta}/indice.json`, JSON.stringify(ids, null, 2) + "\n");
    }

    function _markCurrent(id: string): void {
        atual = id;
        CUtils.mkdirp(pasta);
        CUtils.writeFile(`${pasta}/atual.json`, JSON.stringify({
            id
        }) + "\n");
    }

    function _newId(nome: string): string {
        let base = nome.toLowerCase();
        try {
            base = base.normalize("NFD").replace(/[̀-ͯ]/g, "");
        } catch (e) {}
        base = base.replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "") || "preset";
        let id = base;
        for (let n = 2; lista.some(p => p.id === id) || id === idAnterior; n++)
            id = `${base}-${n}`;
        return id;
    }

    readonly property var visualKeys: ({
            "shell.json": ["appearance", "bar", "border", "background", "dashboard"],
            "shell-tokens.json": "*",
            "extras.json": ["wallBeat", "parallax", "dashEdge", "dashIsland", "dashElo", "dashPages", "dashHoverPage", "dockEdge", "dockIsland", "islandGap"],
            "dock.json": ["showOnHover", "maxSlots", "iconTint", "iconFill", "iconsEverywhere", "iconColour", "iconVariant", "iconSaturation", "iconCustom"],
            "widgets.json": "*",
            "widgets-ii.json": "*",
            "elements.json": "*",
            "relogio-end4.json": ["background"]
        })

    readonly property var presetDefaults: ({
            "extras.json": {
                dashEdge: "top",
                dashIsland: false,
                dashPages: [],
                dashHoverPage: 0,
                dockEdge: "bottom",
                dockIsland: false,
                islandGap: 10
            },
            "dock.json": {
                iconTint: "original",
                iconFill: false,
                iconsEverywhere: false,
                iconColour: "primary",
                iconVariant: "auto",
                iconSaturation: 1,
                iconCustom: "#d0bcff"
            }
        })

    function _isVisual(file: string, key: string): bool {
        const rule = visualKeys[file];
        if (file === "extras.json")
            return rule.some(prefix => key.startsWith(prefix));
        return rule.includes(key);
    }

    function _readJson(path: string): var {
        try {
            return JSON.parse(CUtils.readFile(path) || "{}");
        } catch (e) {
            return null;
        }
    }

    function _storeVisual(file: string, real: string, target: string): bool {
        const rule = visualKeys[file];
        if (!rule || !CUtils.fileExists(real))
            return false;
        if (rule === "*")
            return CUtils.copyFile(_url(real), _url(target), true);
        const data = _readJson(real);
        if (!data)
            return false;
        const out = {};
        for (const key of Object.keys(data))
            if (_isVisual(file, key))
                out[key] = data[key];
        return CUtils.writeFile(target, JSON.stringify(out, null, 4) + "\n");
    }

    function _applyVisual(file: string, source: string, real: string): void {
        const rule = visualKeys[file];
        if (!rule || !CUtils.fileExists(source))
            return;
        if (rule === "*") {
            CUtils.copyFile(_url(source), _url(real), true);
            return;
        }
        const preset = _readJson(source);
        const current = _readJson(real) ?? {};
        if (!preset)
            return;
        for (const [key, value] of Object.entries(presetDefaults[file] ?? {}))
            if (!(key in preset))
                preset[key] = value;
        for (const key of Object.keys(preset))
            if (_isVisual(file, key))
                current[key] = preset[key];
        CUtils.writeFile(real, JSON.stringify(current, null, 4) + "\n");
    }

    function _url(caminho: string): url {
        return Qt.resolvedUrl(`file://${caminho}`);
    }

    function _copyTo(id: string, nome: string): void {
        const dir = `${pasta}/${id}`;
        CUtils.mkdirp(dir);
        const stored = [];
        for (const [a, real] of Object.entries(arquivos)) {
            if (root._storeVisual(a, real, `${dir}/${a}`))
                stored.push(a);
            else
                CUtils.deleteFile(_url(`${dir}/${a}`));
        }
        const pal = Colours.current;
        const meta = {
            nome,
            criado: Date.now(),
            arquivos: stored,
            wallpaper: Wallpapers.actualCurrent,
            esquema: {
                name: Colours.scheme,
                flavour: Colours.flavour,
                mode: Colours.currentLight ? "light" : "dark",
                variant: Colours.variant
            },
            cores: [pal.m3primary, pal.m3secondary, pal.m3tertiary, pal.m3surface, pal.m3primaryContainer].map(c => String(c))
        };
        CUtils.writeFile(`${dir}/preset.json`, JSON.stringify(meta, null, 2) + "\n");
    }

    function _schedule(fn: var): void {
        GlobalConfig.save();
        TokenConfig.save();
        _queue = [..._queue, fn];
        espera.restart();
    }

    function salvar(nome: string, region: string): string {
        nome = nome.trim() || "Preset";
        const id = _newId(nome);
        _schedule(() => {
            root._copyTo(id, nome);
            root._writeIndex([...root.lista.map(p => p.id).filter(i => i !== id && i !== root.idAnterior), id, ...(root.temAnterior ? [root.idAnterior] : [])]);
            root._markCurrent(id);
            root._preview(id, region);
        });
        return id;
    }

    function atualizar(id: string, region: string): void {
        const p = lista.find(p => p.id === id);
        if (!p)
            return;
        _schedule(() => {
            root._copyTo(id, p.nome);
            root._markCurrent(id);
            root._preview(id, region);
        });
    }

    function _preview(id: string, region: string): void {
        if (!region)
            return;
        previewProc.command = ["grim", "-g", region, "-s", "0.5", "-t", "jpeg", "-q", "85", `${pasta}/${id}/previa.jpg`];
        previewProc.running = true;
    }

    function renomear(id: string, nome: string): void {
        const p = lista.find(p => p.id === id);
        nome = nome.trim();
        if (!p || !nome)
            return;
        const meta = Object.assign({}, p, {
            nome
        });
        delete meta.id;
        delete meta.previa;
        CUtils.writeFile(`${pasta}/${id}/preset.json`, JSON.stringify(meta, null, 2) + "\n");
        refresh();
    }

    function erase(id: string): void {
        if (!lista.some(p => p.id === id))
            return;
        _writeIndex(lista.map(p => p.id).filter(i => i !== id));
        Quickshell.execDetached(["rm", "-r", "--", `${pasta}/${id}`]);
        if (atual === id)
            _markCurrent("");
        refresh();
    }

    function aplicar(id: string, withLook: bool): void {
        if (!lista.some(p => p.id === id))
            return;
        _schedule(() => root._applyNow(id, withLook));
    }

    function _applyNow(id: string, withLook: bool): void {
        const p = lista.find(p => p.id === id);
        if (!p)
            return;
        if (id !== idAnterior) {
            _copyTo(idAnterior, "Antes do último preset");
            if (!temAnterior)
                _writeIndex([...lista.map(p => p.id), idAnterior]);
        }
        const dir = `${pasta}/${id}`;
        for (const [a, real] of Object.entries(arquivos)) {
            if ((p.arquivos ?? []).includes(a))
                root._applyVisual(a, `${dir}/${a}`, real);
        }
        if (withLook)
            _applyLook(p);
        _markCurrent(id === idAnterior ? "" : id);
    }

    function undo(): void {
        aplicar(idAnterior, true);
    }

    function _applyLook(p: var): void {
        const e = p.esquema ?? {};
        const cores = ["eclipse", "scheme", "set"];
        if (e.name)
            cores.push("-n", e.name);
        if (e.flavour)
            cores.push("-f", e.flavour);
        if (e.mode)
            cores.push("-m", e.mode);
        if (e.variant)
            cores.push("-v", e.variant);
        colorsProc.command = cores;
        if (p.wallpaper && p.wallpaper !== Wallpapers.actualCurrent && CUtils.fileExists(p.wallpaper)) {
            procWall.command = ["eclipse", "wallpaper", "-f", p.wallpaper, "-N"];
            procWall.running = true;
        } else if (cores.length > 3) {
            colorsProc.running = true;
        }
    }

    Timer {
        id: espera

        interval: 700
        onTriggered: {
            const fila = root._queue;
            for (const fn of fila)
                fn();
            root._queue = [];
            root.refresh();
        }
    }

    Process {
        id: previewProc

        onExited: {
            root.revision++;
            root.refresh();
        }
    }

    Process {
        id: procWall

        onExited: {
            if (colorsProc.command.length > 3)
                colorsProc.running = true;
        }
    }

    Process {
        id: colorsProc
    }

    function cycle(step: int): void {
        const ids = lista.map(p => p.id).filter(i => i !== idAnterior);
        if (ids.length === 0)
            return;
        const i = ids.indexOf(atual);
        const next = ids[((i < 0 ? (step > 0 ? -1 : 0) : i) + step + ids.length) % ids.length];
        aplicar(next, true);
        const nome = lista.find(p => p.id === next)?.nome ?? next;
        Toaster.toast(Tr.tr("Preset"), nome, "palette", Toast.Info);
    }

    IpcHandler {
        target: "presets"

        function next(): void {
            root.cycle(1);
        }

        function previous(): void {
            root.cycle(-1);
        }

        function apply(id: string): void {
            root.aplicar(id, true);
        }

        function list(): string {
            return root.lista.filter(p => p.id !== root.idAnterior).map(p => `${p.id}\t${p.nome}${p.id === root.atual ? "\t*" : ""}`).join("\n");
        }
    }
}
