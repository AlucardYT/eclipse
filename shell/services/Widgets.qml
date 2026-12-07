pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.services

Singleton {
    id: root

    readonly property var catalog: {
        try {
            return JSON.parse(CUtils.readFile(Quickshell.shellPath("modules/widgets/catalog.json")));
        } catch (e) {
            console.warn("Widgets: unreadable catalog:", e);
            return [];
        }
    }
    readonly property var byType: {
        const m = {};
        for (const t of catalog)
            m[t.id] = t;
        return m;
    }
    readonly property var categories: [...new Set(catalog.map(t => t.categoria))]
    readonly property var optionSchemas: {
        const m = {};
        for (const t of catalog) {
            if (!t.options)
                continue;
            try {
                m[t.id] = JSON.parse(CUtils.readFile(Quickshell.shellPath(`modules/widgets/options/${t.id}.json`)));
            } catch (e) {
                console.warn("Widgets: unreadable options for", t.id, e);
            }
        }
        return m;
    }

    property alias instancias: adapter.instancias
    property alias grade: adapter.grade
    readonly property bool gridActive: grade?.ativa ?? false
    readonly property int gridColumns: grade?.colunas ?? 60
    readonly property real snapGap: grade?.espaco ?? 3
    property bool editando: false
    property string monitorEditando: ""
    property bool catalogOpen: false
    property string recente: ""
    property string selectedId: ""
    property var selecao: []
    readonly property bool multiple: selecao.length > 1
    property string dragSource: ""
    property real dragDx: 0
    property real dragDy: 0

    property bool _batch: false
    property real guideX: -1
    property real guideY: -1
    property var reguas: []

    property var _before: []
    property var _after: []
    property string _lastKey: ""
    property real _lastHour: 0
    readonly property bool canUndo: _before.length > 0
    readonly property bool canRedo: _after.length > 0

    readonly property string activeMonitor: Hypr.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? ""


    property var sizes: ({})

    property real _savedAt: 0

    onSelectedIdChanged: if (!selecao.includes(selectedId))
        selecao = selectedId ? [selectedId] : []

    function setGrid(fields: var): void {
        grade = Object.assign({
            ativa: false,
            colunas: 60
        }, grade ?? {}, fields);
    }

    function snapToGrid(x: real, y: real, w: real, h: real): point {
        const c = w / Math.max(4, gridColumns);
        return Qt.point(Math.round(x / c) * c, Math.round(y / c) * c);
    }

    function selecionar(ids: var, principal: string): void {
        selecao = ids;
        selectedId = ids.length ? (ids.includes(principal) ? principal : ids[ids.length - 1]) : "";
    }

    function toggleSelection(id: string): void {
        if (selecao.includes(id)) {
            const resto = selecao.filter(i => i !== id);
            selecionar(resto, selectedId === id ? (resto[resto.length - 1] ?? "") : selectedId);
        } else {
            selecionar([...selecao, id], id);
        }
    }

    function alvos(id: string): var {
        return selecao.includes(id) ? selecao : [id];
    }

    function batched(fn: var): void {
        _store("");
        _batch = true;
        try {
            fn();
        } finally {
            _batch = false;
        }
    }

    function moveGroup(ids: var, dx: real, dy: real): void {
        for (const id of ids) {
            const i = instancias.find(o => o.id === id);
            if (!i)
                continue;
            dx = Math.max(-i.x, Math.min(0.98 - i.x, dx));
            dy = Math.max(-i.y, Math.min(0.98 - i.y, dy));
        }
        batched(() => {
            for (const id of ids) {
                const i = instancias.find(o => o.id === id);
                if (i)
                    _change(id, {
                        x: Math.max(0, Math.min(0.98, i.x + dx)),
                        y: Math.max(0, Math.min(0.98, i.y + dy))
                    });
            }
        });
    }

    function _store(chave: string): void {
        if (_batch)
            return;
        const agora = Date.now();
        if (chave && chave === _lastKey && agora - _lastHour < 800) {
            _lastHour = agora;
            return;
        }
        _lastKey = chave;
        _lastHour = agora;
        _before = [..._before.slice(-49), JSON.stringify(instancias)];
        _after = [];
    }

    function undo(): void {
        if (!_before.length)
            return;
        _after = [..._after, JSON.stringify(instancias)];
        const l = [..._before];
        instancias = JSON.parse(l.pop());
        _before = l;
        _lastKey = "";
    }

    function redo(): void {
        if (!_after.length)
            return;
        _before = [..._before, JSON.stringify(instancias)];
        const l = [..._after];
        instancias = JSON.parse(l.pop());
        _after = l;
        _lastKey = "";
    }

    function doMonitor(monitor: string): var {
        return instancias.filter(i => i.monitor === monitor);
    }

    function editar(monitor: string): void {
        Editor.open("", monitor);
    }

    function openGallery(monitor: string): void {
        Editor.open("add", monitor);
    }

    function editInEditor(monitor: string): void {
        if (!editando) {
            _before = [];
            _after = [];
        }
        monitorEditando = monitor || activeMonitor;
        editando = true;
    }

    function stopEditing(): void {
        selectedId = "";
        selecao = [];
        guideX = -1;
        guideY = -1;
        reguas = [];
        editando = false;
        catalogOpen = false;
        monitorEditando = "";
    }

    function adicionar(tipo: string, monitor: string, x: real, y: real): string {
        if (!byType[tipo])
            return "";
        const id = `${tipo}-${Date.now().toString(36)}`;
        const size = byType[tipo].sized ? (byType[tipo].tamanho ?? [0.5, 0.25]) : null;
        _store("");
        const fresh = {
            id,
            tipo,
            monitor,
            x: size ? Math.max(0, Math.min(1 - size[0], x)) : Math.max(0, Math.min(0.95, x)),
            y: size ? Math.max(0, Math.min(1 - size[1], y)) : Math.max(0, Math.min(0.95, y)),
            escala: byType[tipo].escala ?? 1,
            opcoes: {}
        };
        if (size) {
            fresh.w = size[0];
            fresh.h = size[1];
        }
        instancias = [...instancias, fresh];
        recente = id;
        selectedId = id;
        clearRecent.restart();
        return id;
    }

    function _change(id: string, fields: var): void {
        instancias = instancias.map(i => i.id === id ? Object.assign({}, i, fields) : i);
    }

    function mover(id: string, x: real, y: real): void {
        _store("");
        _change(id, {
            x: Math.max(0, Math.min(0.98, x)),
            y: Math.max(0, Math.min(0.98, y))
        });
    }

    function escalar(id: string, escala: real, pivoX: real, pivoY: real): void {
        const px = pivoX === undefined || isNaN(pivoX) ? 0.5 : pivoX;
        const py = pivoY === undefined || isNaN(pivoY) ? 0.5 : pivoY;
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        const nova = Math.max(0.4, Math.min(3, escala));
        const t = sizes[id];
        const fields = {
            escala: nova
        };
        if (t && t.tw > 0 && t.th > 0) {
            const d = nova - (i.escala ?? 1);
            fields.x = Math.max(0, Math.min(0.98, i.x - t.w * d * px / t.tw));
            fields.y = Math.max(0, Math.min(0.98, i.y - t.h * d * py / t.th));
        }
        _store(`escalar:${id}`);
        _change(id, fields);
    }

    function resize(id: string, x: real, y: real, w: real, h: real): void {
        const nw = Math.max(0.04, Math.min(1, w));
        const nh = Math.max(0.04, Math.min(1, h));
        _store(`resize:${id}`);
        _change(id, {
            x: Math.max(0, Math.min(1 - nw, x)),
            y: Math.max(0, Math.min(1 - nh, y)),
            w: nw,
            h: nh
        });
    }

    function optionSchema(tipo: string): var {
        return optionSchemas[tipo] ?? [];
    }

    function option(instance: var, key: string): var {
        const v = instance?.opcoes?.[key];
        if (v !== undefined)
            return v;
        return optionSchema(instance?.tipo ?? "").find(e => e.key === key)?.default;
    }

    function options(instance: var): var {
        const out = {};
        for (const e of optionSchema(instance?.tipo ?? ""))
            out[e.key] = instance?.opcoes?.[e.key] ?? e.default;
        return out;
    }

    function setWidgetOption(ids: var, key: string, amount: var): void {
        _store(`option:${ids.join(",")}:${key}`);
        _batch = true;
        ids.forEach(i => setOption(i, key, amount));
        _batch = false;
    }

    function setOption(id: string, chave: string, amount: var): void {
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        const opcoes = Object.assign({}, i.opcoes ?? {});
        if (amount === undefined)
            delete opcoes[chave];
        else
            opcoes[chave] = amount;
        _change(id, {
            opcoes
        });
    }

    function remover(id: string): void {
        _store("");
        instancias = instancias.filter(i => i.id !== id);
        if (selecao.includes(id))
            selecao = selecao.filter(i => i !== id);
        if (selectedId === id)
            selectedId = selecao[selecao.length - 1] ?? "";
    }

    function empurrar(id: string, dx: real, dy: real, precise: bool): void {
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        const tela = precise ? Quickshell.screens.find(s => s.name === i.monitor) : null;
        if (tela) {
            dx = Math.sign(dx) / tela.width;
            dy = Math.sign(dy) / tela.height;
        } else if (gridActive) {
            const cx = 1 / Math.max(4, gridColumns);
            dx = Math.sign(dx) * cx;
            dy = Math.sign(dy) * cx * 16 / 9;
        }
        _store(`empurrar:${id}`);
        _change(id, {
            x: Math.max(0, Math.min(0.98, i.x + dx)),
            y: Math.max(0, Math.min(0.98, i.y + dy))
        });
    }

    function bringToFront(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (!i || instancias[instancias.length - 1].id === id)
            return;
        _store("");
        instancias = [...instancias.filter(o => o.id !== id), i];
    }

    function sendToBack(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (!i || instancias[0].id === id)
            return;
        _store("");
        instancias = [i, ...instancias.filter(o => o.id !== id)];
    }

    function _box(i: var): var {
        const t = sizes[i.id];
        const w = t && t.tw > 0 ? t.w * (i.escala ?? 1) / t.tw : 0;
        const h = t && t.th > 0 ? t.h * (i.escala ?? 1) / t.th : 0;
        return {
            x: i.x,
            y: i.y,
            w,
            h
        };
    }

    function align(ids: var, modo: string): void {
        const lista = instancias.filter(i => ids.includes(i.id));
        if (lista.length < 2)
            return;
        const cx = lista.map(_box);
        const x0 = Math.min(...cx.map(c => c.x)), x1 = Math.max(...cx.map(c => c.x + c.w));
        const y0 = Math.min(...cx.map(c => c.y)), y1 = Math.max(...cx.map(c => c.y + c.h));
        _store("");
        _batch = true;
        lista.forEach((i, n) => {
            const c = cx[n];
            const fields = {};
            if (modo === "esquerda")
                fields.x = x0;
            else if (modo === "centroH")
                fields.x = (x0 + x1) / 2 - c.w / 2;
            else if (modo === "direita")
                fields.x = x1 - c.w;
            else if (modo === "topo")
                fields.y = y0;
            else if (modo === "centroV")
                fields.y = (y0 + y1) / 2 - c.h / 2;
            else if (modo === "base")
                fields.y = y1 - c.h;
            _change(i.id, fields);
        });
        _batch = false;
    }

    function distribute(ids: var, eixo: string): void {
        const lista = instancias.filter(i => ids.includes(i.id)).map(i => ({
                    i,
                    c: _box(i)
                }));
        if (lista.length < 3)
            return;
        const pos = eixo === "x" ? "x" : "y", tam = eixo === "x" ? "w" : "h";
        lista.sort((a, b) => a.c[pos] - b.c[pos]);
        const inicio = lista[0].c[pos], fim = lista[lista.length - 1].c[pos] + lista[lista.length - 1].c[tam];
        const occupied = lista.reduce((s, o) => s + o.c[tam], 0);
        const gap = (fim - inicio - occupied) / (lista.length - 1);
        _store("");
        _batch = true;
        let p = inicio;
        for (const o of lista) {
            _change(o.i.id, {
                [pos]: p
            });
            p += o.c[tam] + gap;
        }
        _batch = false;
    }

    function originalSize(id: string): void {
        const i = instancias.find(i => i.id === id);
        const size = i ? byType[i.tipo]?.tamanho : null;
        if (i && byType[i.tipo]?.sized && size)
            return resize(id, i.x + ((i.w ?? size[0]) - size[0]) / 2, i.y + ((i.h ?? size[1]) - size[1]) / 2, size[0], size[1]);
        escalar(id, 1, 0.5, 0.5);
    }

    function setAppearance(id: string, fields: var): void {
        const i = instancias.find(i => i.id === id);
        if (!i)
            return;
        _store(`aparencia:${id}:${Object.keys(fields).join(",")}`);
        _change(id, {
            opcoes: Object.assign({}, i.opcoes ?? {}, {
                aparencia: Object.assign({}, i.opcoes?.aparencia ?? {}, fields)
            })
        });
    }

    function removeType(tipo: string): void {
        instancias = instancias.filter(i => i.tipo !== tipo);
    }

    function duplicate(id: string): void {
        const i = instancias.find(i => i.id === id);
        if (i)
            adicionar(i.tipo, i.monitor, i.x + 0.02, i.y + 0.02);
    }

    Timer {
        id: clearRecent

        interval: 2500
        onTriggered: root.recente = ""
    }

    IpcHandler {
        target: "widgets"

        function editar(): void {
            root.editar("");
        }

        function adicionar(): void {
            root.openGallery("");
        }

        function editarEm(monitor: string): void {
            root.editar(monitor);
        }

        function adicionarEm(monitor: string): void {
            root.openGallery(monitor);
        }

        function colocar(tipo: string, monitor: string, x: real, y: real): string {
            return root.adicionar(tipo, monitor || root.activeMonitor, x, y);
        }

        function remover(id: string): void {
            root.remover(id);
        }

        function medidas(): string {
            return JSON.stringify(root.sizes);
        }

        function escalar(id: string, escala: real): void {
            root.escalar(id, escala, 0.5, 0.5);
        }

        function selecionar(id: string): void {
            root.selectedId = id;
        }

        function aparencia(id: string, json: string): void {
            root.setAppearance(id, JSON.parse(json));
        }

        function grade(ativa: bool): void {
            root.setGrid({
                ativa
            });
        }

        function tipos(): string {
            return root.catalog.map(t => `${t.id}\t${t.categoria}\t${t.nome}`).join("\n");
        }

        function pronto(): void {
            Editor.close();
        }

        function alternar(): void {
            Editor.toggle("");
        }

        function listar(): string {
            return root.instancias.map(i => `${i.id}\t${i.monitor}\t${Math.round(i.x * 100)}%,${Math.round(i.y * 100)}%`).join("\n");
        }
    }

    Timer {
        id: gravar

        interval: 150
        onTriggered: {
            arquivo.writeAdapter();
            root._savedAt = Date.now();
        }
    }

    FileView {
        id: arquivo

        path: `${Quickshell.env("HOME")}/.config/eclipse/widgets.json`
        watchChanges: true
        onFileChanged: if (!gravar.running && Date.now() - root._savedAt > 800)
            reload()
        onAdapterUpdated: gravar.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property var instancias: []
            property var grade: ({
                    ativa: false,
                    colunas: 60
                })
        }
    }
}
