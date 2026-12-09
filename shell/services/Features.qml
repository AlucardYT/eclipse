pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string statePath: `${home}/.config/eclipse/features.json`
    readonly property string keybindsPath: `${home}/.config/eclipse/hypr-features.lua`

    readonly property var registry: read(Quickshell.shellPath("features.json"), [])
    readonly property var byId: {
        const map = {};
        for (const f of registry)
            map[f.id] = f;
        return map;
    }
    readonly property var visualIds: registry.filter(f => f.visual).map(f => f.id)
    // Features whose tool is installed. One with "needs" (a path under ~) stays off
    // and out of Configurações until that file exists, e.g. personal plugins.
    readonly property var shown: registry.filter(f => installed(f.id))

    property var overrides: load()
    readonly property var state: resolve(overrides)
    property var applied: null

    signal toggled(id: string, value: bool)

    function read(path: string, fallback: var): var {
        if (!CUtils.fileExists(path))
            return fallback;
        try {
            const text = CUtils.readFile(path);
            return text ? JSON.parse(text) : fallback;
        } catch (e) {
            return fallback;
        }
    }

    function load(): var {
        if (CUtils.fileExists(statePath))
            return read(statePath, {});
        const migrated = migrate();
        CUtils.writeFile(statePath, JSON.stringify(migrated, null, 4) + "\n");
        return migrated;
    }

    function migrate(): var {
        const out = {};
        const legacy = {
            avisos: "alerts",
            letras: "lyrics",
            painel: "gamepanel",
            end4: "end4clock",
            widgets: "widgets",
            osk: "osk",
            emojikb: "emojikb",
            cheatsheet: "cheatsheet"
        };
        for (const id of read(`${home}/.config/eclipse/plugins.json`, {}).desligados ?? [])
            if (legacy[id])
                out[legacy[id]] = false;
        const extras = read(`${home}/.config/eclipse/extras.json`, {});
        if (extras.parallax !== undefined)
            out.parallax = !!extras.parallax;
        if (extras.wallBeat !== undefined)
            out.wallbeat = !!extras.wallBeat;
        if (extras.barWorkspaceMusicPeek === false)
            out.musicpeek = false;
        if (read(`${home}/.config/eclipse/dock.json`, {}).enabled === false)
            out.dock = false;
        return out;
    }

    function installed(id: string): bool {
        const f = byId[id];
        return !f?.needs || CUtils.fileExists(`${home}/${f.needs}`);
    }

    function wanted(id: string, ov: var): bool {
        const f = byId[id];
        if (!f || f.core)
            return true;
        const o = (ov ?? overrides)[id];
        return o === undefined ? f.default !== false : !!o;
    }

    function resolve(ov: var): var {
        const out = {};
        const visit = (id, stack) => {
            if (out[id] !== undefined)
                return out[id];
            if (stack.includes(id))
                return false;
            const f = byId[id];
            if (!f)
                return true;
            let on = installed(id) && wanted(id, ov);
            for (const dep of f.requires ?? [])
                on = visit(dep, stack.concat(id)) && on;
            out[id] = on;
            return on;
        };
        for (const f of registry)
            visit(f.id, []);
        return out;
    }

    function on(id: string): bool {
        return state[id] ?? true;
    }

    function slotOn(area: string, slot: string): bool {
        for (const f of registry)
            if ((f[area] ?? []).includes(slot))
                return on(f.id);
        return true;
    }

    function dependents(id: string): list<string> {
        const out = [];
        const walk = target => {
            for (const f of registry)
                if ((f.requires ?? []).includes(target) && !out.includes(f.id)) {
                    out.push(f.id);
                    walk(f.id);
                }
        };
        walk(id);
        return out;
    }

    function requirements(id: string): list<string> {
        const out = [];
        const walk = target => {
            for (const dep of byId[target]?.requires ?? [])
                if (!out.includes(dep) && !byId[dep]?.core) {
                    out.push(dep);
                    walk(dep);
                }
        };
        walk(id);
        return out;
    }

    function set(id: string, value: bool): list<string> {
        const f = byId[id];
        if (!f || f.core)
            return [];
        const next = Object.assign({}, overrides);
        const touched = [id].concat(value ? requirements(id) : dependents(id).filter(d => wanted(d, next)));
        for (const t of touched)
            next[t] = value;
        overrides = next;
        save();
        toggled(id, value);
        return touched;
    }

    function save(): void {
        stateFile.setText(JSON.stringify(overrides, null, 4) + "\n");
    }

    function keybindsLua(): string {
        const keys = [];
        for (const f of registry)
            if (!on(f.id))
                for (const k of f.keybinds ?? [])
                    keys.push(JSON.stringify(k));
        return `local ok, vars = pcall(require, "variables")

local function resolve(key)
    if key:sub(1, 4) == "var:" then
        return ok and vars[key:sub(5)] or nil
    end
    return key
end

for _, key in ipairs({ ${keys.join(", ")} }) do
    local k = resolve(key)
    if type(k) == "table" then
        for _, each in ipairs(k) do
            pcall(hl.unbind, each)
        end
    elseif type(k) == "string" then
        pcall(hl.unbind, k)
    end
end
`;
    }

    function syncKeybinds(): void {
        const text = keybindsLua();
        if (CUtils.fileExists(keybindsPath) && CUtils.readFile(keybindsPath) === text)
            return;
        CUtils.writeFile(keybindsPath, text);
        Quickshell.execDetached(["hyprctl", "reload"]);
    }

    function syncUnits(previous: var): void {
        for (const f of registry) {
            if (!(f.units?.length) || previous[f.id] === state[f.id])
                continue;
            Quickshell.execDetached(["systemctl", "--user", state[f.id] ? "enable" : "disable", "--now"].concat(f.units));
        }
    }

    Component.onCompleted: {
        applied = state;
        syncKeybinds();
    }

    onStateChanged: {
        const previous = applied;
        if (!previous)
            return;
        applied = state;
        syncKeybinds();
        syncUnits(previous);
    }

    FileView {
        id: stateFile

        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const next = JSON.parse(text() || "{}");
                if (JSON.stringify(next) !== JSON.stringify(root.overrides))
                    root.overrides = next;
            } catch (e) {}
        }
    }

    IpcHandler {
        target: "features"

        function list(): string {
            return JSON.stringify(root.registry.map(f => ({
                        id: f.id,
                        on: root.on(f.id),
                        core: !!f.core
                    })));
        }

        function enable(id: string): string {
            return JSON.stringify(root.set(id, true));
        }

        function disable(id: string): string {
            return JSON.stringify(root.set(id, false));
        }

        function isOn(id: string): bool {
            return root.on(id);
        }
    }
}
