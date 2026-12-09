pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.i18n

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string ownPath: `${home}/.config/eclipse/settings.json`

    readonly property var stores: ({
            shell: GlobalConfig,
            tokens: TokenConfig,
            extras: ShellExtras,
            sunrice: Sunrice,
            dock: DockSettings,
            pauser: WallpaperPauser,
            wallpapers: Wallpapers
        })
    readonly property list<string> types: ["bool", "int", "real", "choice", "text", "color", "list"]

    readonly property var schema: load()
    readonly property var byId: {
        const map = {};
        for (const s of schema)
            map[s.id] = s;
        return map;
    }

    property var own: loadOwn()
    property string screenTarget

    readonly property var sections: readJson("settings/sections.json", [])
    readonly property var textIndex: readJson("settings/search-index.json", [])

    signal changed(id: string, value: var, previous: var)

    function load(): var {
        const out = [];
        for (const f of Features.shown) {
            if (!f.settings)
                continue;
            let entries = [];
            try {
                entries = JSON.parse(CUtils.readFile(Quickshell.shellPath(f.settings)) || "[]");
            } catch (e) {
                console.warn(`Settings: bad schema ${f.settings}: ${e}`);
            }
            for (const e of entries)
                out.push(Object.assign({
                    feature: f.id,
                    category: f.category,
                    group: ""
                }, e, {
                    id: `${f.id}.${e.key}`
                }));
        }
        return out;
    }

    function source(entry: var): var {
        const src = entry.source ?? `own:${entry.key}`;
        const colon = src.indexOf(":");
        return {
            store: src.slice(0, colon),
            path: src.slice(colon + 1).split(".")
        };
    }

    function target(entry: var): var {
        const s = source(entry);
        let obj = s.store === "shell" && screenTarget !== "" ? GlobalConfig.forScreen(screenTarget) : stores[s.store];
        if (!obj)
            return null;
        for (let i = 0; i < s.path.length - 1; i++) {
            obj = obj[s.path[i]];
            if (obj === undefined || obj === null)
                return null;
        }
        return {
            object: obj,
            key: s.path[s.path.length - 1]
        };
    }

    function readJson(path: string, fallback: var): var {
        try {
            return JSON.parse(CUtils.readFile(Quickshell.shellPath(path)) || "null") ?? fallback;
        } catch (e) {
            console.warn(`Settings: bad ${path}: ${e}`);
            return fallback;
        }
    }

    function sectionVisible(s: var): bool {
        if (!s)
            return false;
        if (s.feature && !Features.on(s.feature))
            return false;
        return !s.developerOnly || GlobalConfig.general.developerMode;
    }

    function findRoute(route: string): var {
        const [category, id, sub] = (route ?? "").split("/");
        const section = sections.find(s => s.category === category && s.id === id) ?? (id ? sections.find(s => s.id === id) : null) ?? null;
        const page = section && sub ? (section.subpages ?? []).find(p => p.id === sub) ?? null : null;
        return {
            category: section?.category ?? category,
            section,
            page
        };
    }

    function loadOwn(): var {
        if (!CUtils.fileExists(ownPath))
            return {};
        try {
            return JSON.parse(CUtils.readFile(ownPath) || "{}");
        } catch (e) {
            return {};
        }
    }

    function readOwn(feature: string): var {
        return own[feature] ?? {};
    }

    function get(id: string): var {
        const entry = byId[id];
        if (!entry)
            return undefined;
        const s = source(entry);
        if (s.store === "feature")
            return Features.on(s.path[0]);
        if (s.store === "own") {
            const v = readOwn(entry.feature)[entry.key];
            return v === undefined ? entry.default : v;
        }
        const t = target(entry);
        return t ? t.object[t.key] : undefined;
    }

    function coerce(entry: var, value: var): var {
        switch (entry.type) {
        case "bool":
            return !!value;
        case "int":
        case "real":
            {
                let n = Number(value);
                if (isNaN(n))
                    return get(entry.id);
                if (entry.type === "int")
                    n = Math.round(n);
                if (entry.min !== undefined)
                    n = Math.max(entry.min, n);
                if (entry.max !== undefined)
                    n = Math.min(entry.max, n);
                return n;
            }
        case "choice":
            return (entry.options ?? []).some(o => o.value === value) ? value : get(entry.id);
        case "list":
            return Array.isArray(value) ? value : [];
        case "color":
            return /^#[0-9a-fA-F]{6}$/.test(String(value)) ? String(value).toLowerCase() : get(entry.id);
        default:
            return String(value);
        }
    }

    function set(id: string, value: var): bool {
        const entry = byId[id];
        if (!entry)
            return false;
        const next = coerce(entry, value);
        const previous = get(id);
        if (JSON.stringify(previous) === JSON.stringify(next))
            return true;
        const s = source(entry);
        if (s.store === "feature") {
            Features.set(s.path[0], next);
        } else if (s.store === "own") {
            const data = Object.assign({}, readOwn(entry.feature));
            data[entry.key] = next;
            const all = Object.assign({}, own);
            all[entry.feature] = data;
            own = all;
            CUtils.writeFile(ownPath, JSON.stringify(all, null, 4) + "\n");
        } else {
            const t = target(entry);
            if (!t)
                return false;
            const setter = t.object["set" + t.key.charAt(0).toUpperCase() + t.key.slice(1)];
            if (typeof setter === "function")
                setter(next);
            else
                t.object[t.key] = next;
            for (const m of entry.mirror ?? []) {
                const mt = target({
                    source: m
                });
                if (mt)
                    mt.object[mt.key] = next;
            }
            if (s.store === "shell")
                (screenTarget !== "" ? GlobalConfig.forScreen(screenTarget) : GlobalConfig).save();
            else if (s.store === "tokens")
                TokenConfig.save();
        }
        changed(id, next, previous);
        return true;
    }

    // Backups: every option and which modules are on, in one file that can go to
    // another machine. Only entries the schema knows are written or read back.
    readonly property string backupDir: `${home}/.local/share/eclipse/backups`

    function snapshot(): var {
        const screen = screenTarget;
        screenTarget = "";
        const values = {};
        for (const e of schema) {
            if (source(e).store === "feature")
                continue;
            const v = get(e.id);
            if (v !== undefined)
                values[e.id] = JSON.parse(JSON.stringify(v));
        }
        screenTarget = screen;
        return {
            format: "eclipse-settings",
            version: 1,
            created: new Date().toISOString(),
            shell: CUtils.version,
            features: Object.assign({}, Features.overrides),
            values: values
        };
    }

    // Returns { ok, changed, skipped, error }.
    function restore(data: var): var {
        if (!data || data.format !== "eclipse-settings" || typeof data.values !== "object")
            return {
                ok: false,
                error: "format"
            };
        const screen = screenTarget;
        screenTarget = "";
        let changed = 0;
        let skipped = 0;
        for (const id in data.features ?? {}) {
            if (!Features.byId[id] || Features.byId[id].core)
                continue;
            const want = !!data.features[id];
            if (Features.wanted(id) !== want) {
                Features.set(id, want);
                changed++;
            }
        }
        for (const id in data.values) {
            if (!byId[id] || source(byId[id]).store === "feature") {
                skipped++;
                continue;
            }
            if (JSON.stringify(get(id)) === JSON.stringify(data.values[id]))
                continue;
            if (set(id, data.values[id]))
                changed++;
            else
                skipped++;
        }
        screenTarget = screen;
        return {
            ok: true,
            changed: changed,
            skipped: skipped
        };
    }

    function restoreFile(path: string): var {
        try {
            return restore(JSON.parse(CUtils.readFile(path) || "null"));
        } catch (e) {
            return {
                ok: false,
                error: "read"
            };
        }
    }

    function reset(id: string): bool {
        const entry = byId[id];
        return entry && entry.default !== undefined ? set(id, entry.default) : false;
    }

    function isDefault(id: string): bool {
        const entry = byId[id];
        return !entry || entry.default === undefined || JSON.stringify(get(id)) === JSON.stringify(entry.default);
    }

    function available(id: string): bool {
        const entry = byId[id];
        if (!entry || !Features.on(entry.feature))
            return false;
        if (!entry.requires)
            return true;
        const negated = entry.requires.startsWith("!");
        const [key, wanted] = (negated ? entry.requires.slice(1) : entry.requires).split("=");
        const value = get(`${entry.feature}.${key}`);
        const on = wanted === undefined ? !!value : String(value) === wanted;
        return negated ? !on : on;
    }

    function fold(text: string): string {
        return (text ?? "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
    }

    function searchable(): var {
        const out = [];
        for (const f of Features.shown)
            if (!f.core)
                out.push({
                    kind: "feature",
                    id: f.id,
                    feature: f.id,
                    category: f.category,
                    label: f.name,
                    description: f.description,
                    keywords: f.keywords ?? []
                });
        for (const s of sections) {
            if (!sectionVisible(s))
                continue;
            const route = `${s.category}/${s.id}`;
            out.push({
                kind: "section",
                id: route,
                feature: s.feature ?? "",
                category: s.category,
                label: s.title,
                description: s.description ?? "",
                icon: s.icon,
                keywords: s.keywords ?? []
            });
            for (const p of s.subpages ?? [])
                out.push({
                    kind: "section",
                    id: `${route}/${p.id}`,
                    feature: s.feature ?? "",
                    category: s.category,
                    label: p.title,
                    description: "",
                    group: s.title,
                    icon: s.icon,
                    keywords: s.keywords ?? []
                });
        }
        for (const t of textIndex) {
            const found = findRoute(t.route);
            if (!sectionVisible(found.section))
                continue;
            out.push({
                kind: "text",
                id: t.route,
                feature: found.section.feature ?? "",
                category: found.category,
                label: t.t,
                description: "",
                group: found.section.title,
                page: found.page?.title ?? "",
                icon: found.section.icon,
                keywords: []
            });
        }
        for (const s of schema)
            out.push({
                kind: "setting",
                id: s.id,
                feature: s.feature,
                category: s.category,
                label: s.label,
                description: s.description ?? "",
                group: s.group,
                keywords: s.keywords ?? []
            });
        return out;
    }

    function search(query: string, limit: int): var {
        const q = fold(query).trim();
        if (!q)
            return [];
        const words = q.split(/\s+/);
        const scored = [];
        for (const item of searchable()) {
            const label = fold(Tr.tr(item.label)) + " " + fold(item.label);
            const extra = [Tr.tr(item.description), item.description, item.group ? Tr.tr(item.group) : "", Tr.tr(Features.byId[item.feature]?.name ?? "")].concat(item.keywords).map(fold).join(" ");
            let score = 0;
            for (const w of words) {
                if (label.startsWith(w))
                    score += 12;
                else if (label.includes(" " + w))
                    score += 8;
                else if (label.includes(w))
                    score += 5;
                else if (extra.includes(w))
                    score += 2;
                else {
                    score = 0;
                    break;
                }
            }
            if (score > 0)
                scored.push(Object.assign({
                    score: item.kind === "feature" || item.kind === "section" ? score + 1 : item.kind === "text" ? score - 1 : score
                }, item));
        }
        scored.sort((a, b) => b.score - a.score);
        return scored.slice(0, limit > 0 ? limit : 30);
    }

    function validate(): var {
        const problems = [];
        const seen = {};
        for (const s of schema) {
            if (seen[s.id])
                problems.push(`${s.id}: duplicated`);
            seen[s.id] = true;
            if (!types.includes(s.type))
                problems.push(`${s.id}: unknown type ${s.type}`);
            if (!s.label)
                problems.push(`${s.id}: no label`);
            if (s.type === "choice" && !(s.options?.length))
                problems.push(`${s.id}: choice without options`);
            const src = source(s);
            if (src.store !== "own" && src.store !== "feature" && !stores[src.store])
                problems.push(`${s.id}: unknown store ${src.store}`);
            else if (src.store !== "own" && get(s.id) === undefined)
                problems.push(`${s.id}: ${s.source} does not resolve`);
        }
        return problems;
    }

    IpcHandler {
        target: "settings"

        function get(id: string): string {
            return JSON.stringify(root.get(id));
        }

        function set(id: string, value: string): bool {
            let v = value;
            try {
                v = JSON.parse(value);
            } catch (e) {}
            return root.set(id, v);
        }

        function list(): string {
            return JSON.stringify(root.schema.map(s => s.id));
        }

        function search(query: string): string {
            return JSON.stringify(root.search(query, 10).map(r => `${r.kind}:${r.id}`));
        }

        function validate(): string {
            return JSON.stringify(root.validate());
        }
    }
}
