pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

// Nexus › Telas: disposição, modo, escala e rotação das telas + regras de workspace.
// Estado salvo em ~/.config/eclipse/telas.json; o Hyprland lê ~/.config/eclipse/hypr-telas.lua
// (gerado aqui, carregado no fim do hypr-user.lua com pcall(require, "hypr-telas")).
// Mudanças de tela aplicam na hora via `hyprctl eval` e voltam sozinhas se não forem confirmadas.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string luaPath: `${home}/.config/eclipse/hypr-telas.lua`
    readonly property int confirmSeconds: 15

    // `hyprctl monitors all -j` (inclui as desligadas)
    property var live: []
    // nome -> { mode, x, y, scale, transform, vrr, disabled, mirror } em edição
    property var draft: ({})
    property var baseline: ({})
    property string selected: ""

    // aplicado e esperando o "Manter"
    property bool pending: false
    property int countdown: 0
    property var previous: ({})

    property int editingRule: -1
    property bool identifying: false
    // cadeado da miniatura: trava a rolagem da página para arrastar as telas em qualquer direção
    property bool lockPage: false

    readonly property alias monitorsSaved: adapter.monitors
    readonly property alias rules: adapter.workspaces

    readonly property var realMonitors: live.filter(m => !isVirtual(m.name))
    readonly property var virtualMonitors: live.filter(m => isVirtual(m.name) && !m.disabled)
    readonly property bool dirty: JSON.stringify(draft) !== JSON.stringify(baseline)

    function isVirtual(name: string): bool {
        // HEADLESS-* = telas criadas pelo streaming (Hermes/Sunshine); o nome muda a cada sessão
        return /^(HEADLESS|WAYLAND|X11)-/.test(name);
    }

    function monitor(name: string): var {
        return live.find(m => m.name === name) ?? null;
    }

    // ---------- EDID (ideia do caelestia-screens) ----------
    // O que cada tela suporta de verdade, lido com edid-decode:
    // { bits, hdr10, nits, bt2020, vrrMin, vrrMax, freesync, vrr }
    property var edid: ({})

    function parseEdid(txt: string): var {
        const info = { bits: 8, hdr10: false, nits: 0, bt2020: false, vrrMin: 0, vrrMax: 0, freesync: false, vrr: false };
        let m = txt.match(/Bits per primary color channel: (\d+)/);
        if (m)
            info.bits = Number(m[1]);
        info.hdr10 = /SMPTE ST2084/.test(txt);
        m = txt.match(/Desired content max luminance: \d+ \(([\d.]+) cd/);
        if (m)
            info.nits = Math.round(Number(m[1]));
        info.bt2020 = /BT2020RGB/.test(txt);
        m = txt.match(/Monitor ranges[^:]*: (\d+)-(\d+) Hz V/);
        if (m) {
            info.vrrMin = Number(m[1]);
            info.vrrMax = Number(m[2]);
        }
        // bloco da AMD (FreeSync) também vale
        m = txt.match(/AMD Vendor-Specific Data Block[\s\S]*?Minimum Refresh Rate: (\d+) Hz[\s\S]*?Maximum Refresh Rate: (\d+) Hz/);
        if (m) {
            info.freesync = true;
            info.vrrMin = Number(m[1]);
            info.vrrMax = Number(m[2]);
        }
        // mesmo teste do amdgpu: faixa contínua com mais de 10 Hz
        info.vrr = info.freesync || (info.vrrMax - info.vrrMin > 10);
        return info;
    }

    // "10-bit · HDR10 até 302 nits · BT.2020 · VRR 48–144 Hz"
    function edidSummary(name: string): string {
        const e = edid[name];
        if (!e)
            return "";
        const parts = [`${e.bits}-bit`];
        if (e.hdr10)
            parts.push(e.nits ? Tr.tr("HDR10 up to %1 nits").arg(e.nits) : "HDR10");
        if (e.bt2020)
            parts.push("BT.2020");
        if (e.vrr)
            parts.push(`VRR ${e.vrrMin}–${e.vrrMax} Hz`);
        return parts.join(" · ");
    }

    // sem EDID lido: deixa tudo liberado
    function supports(name: string, what: string): bool {
        const e = edid[name];
        if (!e)
            return true;
        if (what === "vrr")
            return e.vrr;
        if (what === "10bit")
            return e.bits >= 10;
        if (what === "hdr")
            return e.hdr10;
        return true;
    }

    function refresh(): void {
        if (!edidProc.running)
            edidProc.running = true;
        if (!monProc.running)
            monProc.running = true;
    }

    // ---------- modos e escalas ----------

    function parseMode(mode: string): var {
        const m = /^(\d+)x(\d+)@([\d.]+)/.exec(mode ?? "");
        return m ? { w: parseInt(m[1]), h: parseInt(m[2]), hz: parseFloat(m[3]) } : null;
    }

    function modeString(w: int, h: int, hz: real): string {
        return `${w}x${h}@${(Math.round(hz * 100) / 100).toString()}`;
    }

    function modesOf(name: string): var {
        const m = monitor(name);
        const out = [];
        for (const s of m?.availableModes ?? []) {
            const p = parseMode(s);
            if (p && !out.some(o => o.w === p.w && o.h === p.h && Math.abs(o.hz - p.hz) < 0.01))
                out.push(p);
        }
        return out;
    }

    function resolutionsOf(name: string): var {
        const res = [];
        for (const p of modesOf(name))
            if (!res.some(r => r.w === p.w && r.h === p.h))
                res.push({ w: p.w, h: p.h });
        return res.sort((a, b) => b.w * b.h - a.w * a.h || b.w - a.w);
    }

    function ratesOf(name: string, w: int, h: int): var {
        return modesOf(name).filter(p => p.w === w && p.h === h).map(p => p.hz).sort((a, b) => b - a);
    }

    // Escalas que o Hyprland aceita sem arredondar: múltiplos de 1/120 que dividem a resolução
    function validScales(w: int, h: int): var {
        const out = [];
        for (let n = 120; n <= 360; n++) {
            const s = n / 120;
            const lw = w / s, lh = h / s;
            if (Math.abs(lw - Math.round(lw)) < 0.01 && Math.abs(lh - Math.round(lh)) < 0.01)
                out.push(Math.round(s * 1000) / 1000);
        }
        return out;
    }

    // tamanho lógico (o que ocupa no layout)
    function logicalSize(cfg: var): var {
        const p = parseMode(cfg.mode) ?? { w: 1920, h: 1080 };
        let w = Math.round(p.w / cfg.scale), h = Math.round(p.h / cfg.scale);
        if (cfg.transform % 2 === 1)
            [w, h] = [h, w];
        return { w, h };
    }

    // ---------- rascunho ----------

    function liveConfig(m: var): var {
        const saved = adapter.monitors[m.name] ?? {};
        if (m.disabled || m.width <= 0) {
            // desligada: o Hyprland não informa modo/posição, usa o salvo ou o melhor modo
            const best = modesOf(m.name).sort((a, b) => b.w * b.h - a.w * a.h || b.hz - a.hz)[0] ?? { w: 1920, h: 1080, hz: 60 };
            return Object.assign({ mode: modeString(best.w, best.h, best.hz), x: 0, y: 0, scale: 1, transform: 0, vrr: -1, mirror: "" }, saved, { disabled: true });
        }
        return {
            mode: modeString(m.width, m.height, m.refreshRate),
            x: m.x,
            y: m.y,
            scale: Math.round(m.scale * 1000) / 1000,
            transform: m.transform % 4,
            // durante o "Manter/Reverter" o Hyprland não informa o modo de VRR: vale o que foi aplicado
            vrr: (root.pending ? root.draft[m.name]?.vrr : undefined) ?? saved.vrr ?? -1,
            // cor: o Hyprland informa o formato (2101010 = 10-bit) e o preset de cor
            bitdepth: (root.pending ? root.draft[m.name]?.bitdepth : undefined) ?? saved.bitdepth ?? (/2101010/.test(m.currentFormat ?? "") ? 10 : 8),
            cm: (root.pending ? root.draft[m.name]?.cm : undefined) ?? saved.cm ?? (m.colorManagementPreset || "srgb"),
            disabled: m.disabled,
            mirror: m.mirrorOf && m.mirrorOf !== "none" ? m.mirrorOf : ""
        };
    }

    function rebuildBaseline(): void {
        const b = {};
        for (const m of realMonitors)
            b[m.name] = liveConfig(m);
        baseline = b;
        draft = JSON.parse(JSON.stringify(b));
        if (!realMonitors.some(m => m.name === selected))
            selected = (realMonitors.find(m => m.focused) ?? realMonitors[0])?.name ?? "";
    }

    function resetDraft(): void {
        draft = JSON.parse(JSON.stringify(baseline));
    }

    function setField(name: string, patch: var): void {
        const d = JSON.parse(JSON.stringify(draft));
        const before = d[name] ? logicalSize(d[name]) : null;
        d[name] = Object.assign({}, d[name], patch);
        // a escala tem que continuar válida para o modo novo
        const p = parseMode(d[name].mode);
        if (p && !validScales(p.w, p.h).includes(d[name].scale)) {
            const list = validScales(p.w, p.h);
            d[name].scale = list.reduce((a, b) => Math.abs(b - d[name].scale) < Math.abs(a - d[name].scale) ? b : a, 1);
        }
        const after = logicalSize(d[name]);
        draft = d;
        if ("disabled" in patch || "mirror" in patch || !before || before.w !== after.w || before.h !== after.h)
            relayout(name);
    }

    // ---------- disposição ----------

    function placed(d: var): var {
        // telas que ocupam espaço: ligadas e sem espelho
        return Object.keys(d).filter(n => !d[n].disabled && !d[n].mirror);
    }

    function rect(d: var, n: string): var {
        const s = logicalSize(d[n]);
        return { x: d[n].x, y: d[n].y, w: s.w, h: s.h };
    }

    function overlaps(a: var, b: var): bool {
        return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
    }

    // posição encostada em outra tela mais perto de (x, y), sem sobrepor nenhuma
    function snapPosition(d: var, name: string, x: real, y: real): var {
        const others = placed(d).filter(n => n !== name).map(n => rect(d, n));
        if (others.length === 0)
            return { x: 0, y: 0 };

        const s = logicalSize(d[name]);
        const w = s.w, h = s.h;
        const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
        const grab = Math.max(w, h) * 0.08; // alinha bordas perto
        const align = (v, opts) => {
            for (const o of opts)
                if (Math.abs(v - o) < grab)
                    return o;
            return v;
        };

        const cands = [];
        for (const o of others) {
            // encosta com pelo menos 20% de borda em comum (nada de tocar só na quina)
            const my = Math.max(1, Math.min(h, o.h) * 0.2), mx = Math.max(1, Math.min(w, o.w) * 0.2);
            const yy = align(clamp(y, o.y - h + my, o.y + o.h - my), [o.y, o.y + o.h - h, o.y + (o.h - h) / 2]);
            const xx = align(clamp(x, o.x - w + mx, o.x + o.w - mx), [o.x, o.x + o.w - w, o.x + (o.w - w) / 2]);
            cands.push({ x: o.x + o.w, y: yy }, { x: o.x - w, y: yy }, { x: xx, y: o.y + o.h }, { x: xx, y: o.y - h });
        }

        let best = null, bestD = Infinity;
        for (const c of cands) {
            const r = { x: Math.round(c.x), y: Math.round(c.y), w, h };
            if (others.some(o => overlaps(r, o)))
                continue;
            const dist = (r.x - x) ** 2 + (r.y - y) ** 2;
            if (dist < bestD) {
                bestD = dist;
                best = r;
            }
        }
        return best ?? { x: Math.max(...others.map(o => o.x + o.w)), y: 0 };
    }

    // canto de cima/esquerda em 0,0
    function normalize(d: var): void {
        const names = placed(d);
        if (names.length === 0)
            return;
        const minX = Math.min(...names.map(n => d[n].x)), minY = Math.min(...names.map(n => d[n].y));
        for (const n of names) {
            d[n].x -= minX;
            d[n].y -= minY;
        }
    }

    function moveTo(name: string, x: real, y: real): void {
        const d = JSON.parse(JSON.stringify(draft));
        const p = snapPosition(d, name, x, y);
        d[name].x = p.x;
        d[name].y = p.y;
        normalize(d);
        draft = d;
    }

    // depois de mudar o tamanho de uma tela, as outras voltam a encostar sem sobrepor
    function relayout(changed: string): void {
        const d = JSON.parse(JSON.stringify(draft));
        // tela que acabou de ligar (ou deixou de espelhar) vai para a direita das outras
        if (placed(d).includes(changed) && placed(d).some(n => n !== changed && overlaps(rect(d, n), rect(d, changed)))) {
            const others = placed(d).filter(n => n !== changed).map(n => rect(d, n));
            const p = snapPosition(d, changed, Math.max(...others.map(o => o.x + o.w)), 0);
            d[changed].x = p.x;
            d[changed].y = p.y;
            normalize(d);
            draft = d;
            return;
        }
        const names = placed(d).filter(n => n !== changed);
        const c = d[changed] && placed(d).includes(changed) ? rect(d, changed) : { x: 0, y: 0, w: 0, h: 0 };
        names.sort((a, b) => Math.hypot(d[a].x - c.x, d[a].y - c.y) - Math.hypot(d[b].x - c.x, d[b].y - c.y));
        for (const n of names) {
            const p = snapPosition(d, n, d[n].x, d[n].y);
            d[n].x = p.x;
            d[n].y = p.y;
        }
        normalize(d);
        draft = d;
    }

    // ---------- Lua ----------

    function luaStr(s: string): string {
        return JSON.stringify(s); // aspas e escapes compatíveis com Lua
    }

    function monitorLua(name: string, c: var): string {
        if (c.disabled)
            return `hl.monitor({ output = ${luaStr(name)}, disabled = true })`;
        const parts = [`output = ${luaStr(name)}`, `mode = ${luaStr(c.mode)}`, `position = "${Math.round(c.x)}x${Math.round(c.y)}"`, `scale = ${c.scale}`, `transform = ${c.transform}`];
        if (c.vrr >= 0)
            parts.push(`vrr = ${c.vrr}`);
        if (c.mirror)
            parts.push(`mirror = ${luaStr(c.mirror)}`);
        if (c.bitdepth === 10 || c.cm === "hdr")
            parts.push("bitdepth = 10");
        if (c.cm && c.cm !== "srgb")
            parts.push(`cm = ${luaStr(c.cm)}`);
        return `hl.monitor({ ${parts.join(", ")} })`;
    }

    function ruleLua(r: var): string {
        const parts = [`workspace = ${luaStr(String(r.workspace))}`];
        if (r.monitor)
            parts.push(`monitor = ${luaStr(r.monitor)}`);
        if (r.isDefault)
            parts.push("default = true");
        if (r.persistent)
            parts.push("persistent = true");
        if (r.name)
            parts.push(`default_name = ${luaStr(r.name)}`);
        return `hl.workspace_rule({ ${parts.join(", ")} })`;
    }

    function evalLua(lines: var): void {
        if (lines.length > 0)
            Quickshell.execDetached(["hyprctl", "eval", lines.join("\n")]);
    }

    function writeLua(): void {
        const lines = ["-- Gerado pelo Nexus › Telas. Não edite à mão: é sobrescrito ao salvar."];
        const mons = Object.keys(adapter.monitors).map(n => monitorLua(n, adapter.monitors[n]));
        const rules = adapter.workspaces.map(r => ruleLua(r));
        for (const block of [mons, rules])
            if (block.length > 0)
                lines.push("", ...block);
        writeProc.content = lines.join("\n") + "\n";
        writeProc.running = true;
    }

    // ---------- aplicar / manter / reverter ----------

    function apply(): void {
        if (!dirty || pending)
            return;
        // nunca desligar todas as telas
        if (placed(draft).length === 0)
            return;
        previous = JSON.parse(JSON.stringify(baseline));
        // todas com posição explícita: com "auto" o Hyprland rearruma as outras
        evalLua(Object.keys(draft).map(n => monitorLua(n, draft[n])));
        pending = true;
        countdown = confirmSeconds;
        confirmTimer.restart();
        refreshLater.restart();
    }

    function keep(): void {
        if (!pending)
            return;
        confirmTimer.stop();
        pending = false;
        const saved = {};
        for (const n of Object.keys(draft))
            saved[n] = draft[n];
        adapter.monitors = saved;
        writeLua();
        refreshLater.restart();
    }

    function revert(): void {
        if (!pending)
            return;
        confirmTimer.stop();
        pending = false;
        // religa primeiro e depois desliga, para nunca ficar sem tela
        const names = Object.keys(previous).sort((a, b) => (previous[a].disabled ? 1 : 0) - (previous[b].disabled ? 1 : 0));
        evalLua(names.map(n => monitorLua(n, previous[n])));
        refreshLater.restart();
    }

    function identify(): void {
        identifying = true;
        identifyTimer.restart();
    }

    // ---------- workspaces ----------

    function moveWorkspace(ws: string, mon: string): void {
        Hypr.dispatch(`hl.dsp.workspace.move({ workspace = ${luaStr(ws)}, monitor = ${luaStr(mon)} })`);
    }

    function swapMonitors(a: string, b: string): void {
        Hypr.dispatch(`hl.dsp.workspace.swap_monitors({ monitor1 = ${luaStr(a)}, monitor2 = ${luaStr(b)} })`);
    }

    function renameWorkspace(ws: string, name: string): void {
        Hypr.dispatch(`hl.dsp.workspace.rename({ workspace = ${luaStr(ws)}, name = ${luaStr(name)} })`);
    }

    function addRule(): int {
        const used = adapter.workspaces.map(r => parseInt(r.workspace));
        let n = 1;
        while (used.includes(n))
            n++;
        adapter.workspaces = [...adapter.workspaces, { workspace: n, monitor: selected || (realMonitors[0]?.name ?? ""), isDefault: false, persistent: true, name: "" }];
        scheduleRules();
        return adapter.workspaces.length - 1;
    }

    function setRule(i: int, patch: var): void {
        const list = adapter.workspaces.slice();
        list[i] = Object.assign({}, list[i], patch);
        // um só workspace padrão por tela
        if (patch.isDefault)
            for (let j = 0; j < list.length; j++)
                if (j !== i && list[j].monitor === list[i].monitor && list[j].isDefault)
                    list[j] = Object.assign({}, list[j], { isDefault: false });
        adapter.workspaces = list;
        scheduleRules();
    }

    function removeRule(i: int): void {
        const list = adapter.workspaces.slice();
        list.splice(i, 1);
        adapter.workspaces = list;
        scheduleRules();
    }

    function scheduleRules(): void {
        rulesTimer.restart();
    }

    function applyRules(): void {
        writeLua();
        reloadAfterWrite = true;
    }

    property bool reloadAfterWrite: false

    function afterRulesReload(): void {
        // as regras só valem para workspaces novos: leva os que já existem para a tela certa
        for (const r of adapter.workspaces) {
            if (!r.monitor || !monitor(r.monitor) || monitor(r.monitor).disabled)
                continue;
            const ws = Hypr.workspaces.values.find(w => w.id === parseInt(r.workspace));
            if (ws && ws.monitor?.name !== r.monitor)
                moveWorkspace(String(r.workspace), r.monitor);
            if (ws && r.name && ws.name !== r.name)
                renameWorkspace(String(r.workspace), r.name);
        }
    }

    Component.onCompleted: refresh()

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            const n = event.name;
            if (n === "monitoraddedv2" || n === "monitorremovedv2" || n === "monitoradded" || n === "monitorremoved" || n === "configreloaded")
                refreshLater.restart();
        }
    }

    Timer {
        id: refreshLater

        interval: 600
        onTriggered: root.refresh()
    }

    Timer {
        id: confirmTimer

        interval: 1000
        repeat: true
        onTriggered: {
            root.countdown--;
            if (root.countdown <= 0)
                root.revert();
        }
    }

    Timer {
        id: rulesTimer

        interval: 700
        onTriggered: root.applyRules()
    }

    Timer {
        id: identifyTimer

        interval: 2500
        onTriggered: root.identifying = false
    }

    Process {
        id: edidProc

        // um bloco "== NOME" + saída do edid-decode por conector com EDID
        command: ["sh", "-c", "for f in /sys/class/drm/card*-*/edid; do [ \"$(head -c 8 \"$f\" | wc -c)\" -gt 0 ] || continue; d=${f%/edid}; echo \"== ${d##*/card[0-9]-}\"; edid-decode \"$f\" 2>/dev/null; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const res = {};
                for (const bloco of text.split(/^== /m)) {
                    const nl = bloco.indexOf("\n");
                    if (nl <= 0)
                        continue;
                    res[bloco.slice(0, nl).trim()] = root.parseEdid(bloco.slice(nl + 1));
                }
                root.edid = res;
            }
        }
    }

    Process {
        id: monProc

        command: ["hyprctl", "monitors", "all", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.live = JSON.parse(text);
                } catch (e) {
                    return;
                }
                // sem mexer no que o usuário está editando
                if (!root.dirty || root.pending)
                    root.rebuildBaseline();
                else {
                    const b = {};
                    for (const m of root.realMonitors)
                        b[m.name] = root.liveConfig(m);
                    root.baseline = b;
                }
            }
        }
    }

    Process {
        id: writeProc

        property string content

        // grava num temporário, confere a sintaxe e só então troca o arquivo
        command: ["sh", "-c", "printf '%s' \"$1\" > \"$2.tmp\" && luac -p \"$2.tmp\" && mv \"$2.tmp\" \"$2\"", "sh", content, root.luaPath]
        onExited: code => {
            if (code !== 0)
                console.warn("telas: hypr-telas.lua não foi salvo (erro de sintaxe?)");
            else if (root.reloadAfterWrite)
                reloadProc.running = true;
            root.reloadAfterWrite = false;
        }
    }

    Process {
        id: reloadProc

        command: ["hyprctl", "reload", "config-only"]
        onExited: afterReload.restart()
    }

    Timer {
        id: afterReload

        interval: 500
        onTriggered: root.afterRulesReload()
    }

    FileView {
        path: `${root.home}/.config/eclipse/telas.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property var monitors: ({})
            // [{ workspace, monitor, isDefault, persistent, name }]
            property var workspaces: []
        }
    }

    // "Manter / Reverter" na tela, em cima de tudo
    ConfirmOverlay {}

    // número grande em cada tela (botão Identificar)
    Variants {
        model: root.identifying ? Quickshell.screens : []

        PanelWindow {
            id: idWin

            required property ShellScreen modelData

            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "eclipse-telas-id"
            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            anchors.top: true
            anchors.left: true
            margins.top: 40
            margins.left: 40
            implicitWidth: idCard.implicitWidth
            implicitHeight: idCard.implicitHeight
            color: "transparent"
            mask: Region {}

            StyledRect {
                id: idCard

                implicitWidth: idCol.implicitWidth + 64
                implicitHeight: idCol.implicitHeight + 40
                radius: Tokens.rounding.extraLarge
                color: Colours.palette.m3primaryContainer

                Column {
                    id: idCol

                    anchors.centerIn: parent

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: idWin.modelData.name
                        color: Colours.palette.m3onPrimaryContainer
                        font.pointSize: 40
                        font.weight: Font.Bold
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: idWin.modelData.model || ""
                        color: Colours.palette.m3onPrimaryContainer
                        font.pointSize: 14
                    }
                }
            }
        }
    }
}
