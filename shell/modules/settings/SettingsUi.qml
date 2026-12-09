pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.i18n

Singleton {
    id: root

    property bool open
    property string screenName
    property string page: "home"
    property string query
    property int hit
    property string highlight
    property var recent: []
    property string confirmFeature
    property bool undoing
    property string lastPreset
    property var stack: []
    property string targetScreen
    property var navs: ({})
    readonly property string route: stack.length > 0 ? stack[stack.length - 1].route : page
    readonly property var legacyRoutes: {
        const map = {
            "0/0": "appearance",
            "1/0": "desktop",
            "1/2": "desktop/@lyrics",
            "1/6": "desktop/@parallax",
            "6/0": "panels",
            "6/2": "bar",
            "16/0": "home"
        };
        for (const s of Settings.sections) {
            const base = `${s.category}/${s.id}`;
            if (s.legacy)
                map[s.legacy.join("/")] = base;
            for (const p of s.subpages ?? [])
                if (p.legacy)
                    map[p.legacy.join("/")] = `${base}/${p.id}`;
        }
        return map;
    }

    readonly property var categories: [
        {
            id: "home",
            label: Tr.tr("Home"),
            description: Tr.tr("Overview and presets"),
            icon: "home"
        },
        {
            id: "appearance",
            group: Tr.tr("Personalize"),
            label: Tr.tr("Appearance"),
            description: Tr.tr("Wallpaper, colors, effects"),
            icon: "palette"
        },
        {
            id: "desktop",
            group: Tr.tr("Personalize"),
            label: Tr.tr("Desktop"),
            description: Tr.tr("Clock, lyrics, visualizer and parallax"),
            icon: "wallpaper"
        },
        {
            id: "bar",
            group: Tr.tr("Personalize"),
            label: Tr.tr("Bar"),
            description: Tr.tr("Items, workspaces and their order"),
            icon: "side_navigation"
        },
        {
            id: "panels",
            group: Tr.tr("Personalize"),
            label: Tr.tr("Panels"),
            description: Tr.tr("Dashboard, dock, launcher and sidebar"),
            icon: "dashboard"
        },
        {
            id: "network",
            group: Tr.tr("Connections"),
            label: Tr.tr("Network"),
            description: Tr.tr("Wi-Fi, Ethernet and VPN"),
            icon: "wifi"
        },
        {
            id: "bluetooth",
            group: Tr.tr("Connections"),
            label: Tr.tr("Bluetooth"),
            description: Tr.tr("Devices and pairing"),
            icon: "bluetooth"
        },
        {
            id: "displays",
            group: Tr.tr("Connections"),
            label: Tr.tr("Displays"),
            description: Tr.tr("Resolution, layout and rules"),
            icon: "monitor"
        },
        {
            id: "media",
            group: Tr.tr("Connections"),
            label: Tr.tr("Media"),
            description: Tr.tr("Sound, players, music island and lyrics"),
            icon: "graphic_eq"
        },
        {
            id: "phone",
            group: Tr.tr("Connections"),
            label: Tr.tr("Mobile"),
            description: Tr.tr("Quick Share and your phone"),
            icon: "smartphone"
        },
        {
            id: "apps",
            group: Tr.tr("System"),
            label: Tr.tr("Apps"),
            description: Tr.tr("Default apps, favorites and hidden ones"),
            icon: "apps"
        },
        {
            id: "hyprland",
            group: Tr.tr("System"),
            label: Tr.tr("Hyprland"),
            description: Tr.tr("Keybinds, variables and your config"),
            icon: "keyboard"
        },
        {
            id: "system",
            group: Tr.tr("System"),
            label: Tr.tr("System"),
            description: Tr.tr("Startup, services and plugins"),
            icon: "settings"
        },
        {
            id: "language",
            group: Tr.tr("System"),
            label: Tr.tr("Language"),
            description: Tr.tr("Translations, region and units"),
            icon: "translate"
        },
        {
            id: "about",
            group: Tr.tr("System"),
            label: Tr.tr("About"),
            description: Tr.tr("Version and credits"),
            icon: "info"
        },
        {
            id: "modules",
            label: Tr.tr("Modules"),
            description: Tr.tr("Turn features on or off"),
            icon: "extension",
            separated: true
        }
    ]

    // Look of this window (settings.json, "This window").
    readonly property bool tinted: Settings.get("settings.categoryColors") ?? true
    readonly property string cardStyle: Settings.get("settings.cardStyle") ?? "tonal"
    readonly property bool outline: Settings.get("settings.outline") ?? true
    readonly property bool heroShapes: Settings.get("settings.heroShapes") ?? true
    // Compact density: less air inside and between the cards.
    readonly property bool dense: (Settings.get("settings.density") ?? "comfortable") === "compact"

    function d(n: real): real {
        return dense ? Math.round(n * 0.55) : n;
    }
    // The "Make it yours" popover: "" closed, "window" or "home" (the start page banner).
    property string customising

    // Each area takes one of the scheme's own colour roles, so text and icons keep
    // the contrast the scheme was made with, in dark and light mode alike.
    readonly property var roles: ({
            appearance: "primary",
            desktop: "primary",
            bar: "primary",
            panels: "primary",
            network: "tertiary",
            bluetooth: "tertiary",
            displays: "tertiary",
            media: "tertiary",
            phone: "tertiary",
            apps: "secondary",
            hyprland: "secondary",
            system: "secondary",
            language: "secondary",
            about: "secondary"
        })
    readonly property string tintPage: query.trim() !== "" ? "home" : page
    readonly property color accent: paint(tintPage, "")
    readonly property color onAccent: paint(tintPage, "on")
    readonly property color accentContainer: paint(tintPage, "container")
    readonly property color onAccentContainer: paint(tintPage, "onContainer")

    // part: "" (the colour), "on" (ink on it), "container", "onContainer".
    function paint(cat: string, part: string): color {
        return tone(tinted ? (roles[cat] ?? "primary") : "primary", part);
    }

    function tone(r: string, part: string): color {
        const R = r.charAt(0).toUpperCase() + r.slice(1);
        const key = part === "on" ? `m3on${R}` : part === "container" ? `m3${r}Container` : part === "onContainer" ? `m3on${R}Container` : `m3${r}`;
        return Colours.palette[key];
    }

    function cardFill(dim: bool): color {
        const base = Colours.tPalette.m3surfaceContainer;
        if (cardStyle === "outlined")
            return Qt.alpha(Colours.palette.m3surfaceContainer, dim ? 0.08 : 0.18);
        return dim ? Qt.alpha(Colours.palette.m3surfaceContainer, 0.45) : base;
    }

    function cardBorder(lit: bool, dim: bool): color {
        if (lit)
            return accent;
        if (cardStyle === "outlined")
            return Qt.alpha(Colours.palette.m3outline, dim ? 0.45 : 0.8);
        return Qt.alpha(Colours.palette.m3outlineVariant, dim ? 0.7 : 1);
    }

    readonly property var results: query.trim() === "" ? [] : Settings.search(query, 40)

    onQueryChanged: hit = 0

    function openFirst(): void {
        openResult(hit);
    }

    function openResult(i: int): void {
        const r = results[i];
        if (!r)
            return;
        if (r.kind === "section" || r.kind === "text")
            go(r.id);
        else
            reveal(r.kind, r.id);
    }

    function step(d: int): void {
        if (results.length > 0)
            hit = Math.max(0, Math.min(results.length - 1, hit + d));
    }

    function category(id: string): var {
        return categories.find(c => c.id === id) ?? categories[0];
    }

    function show(target: string): void {
        if (target)
            go(target);
        if (open)
            return;
        screenName = Hypr.focusedMonitor?.name ?? "";
        open = true;
    }

    function close(): void {
        open = false;
        stack = [];
        query = "";
        confirmFeature = "";
    }

    function toggle(): void {
        if (open)
            close();
        else
            show("");
    }

    // Alt+Left / Alt+Right: previous or next area in the menu.
    function cycle(d: int): void {
        const i = categories.findIndex(c => c.id === page);
        const n = categories.length;
        go(categories[((i < 0 ? 0 : i) + d + n) % n].id);
    }

    function go(target: string): void {
        if (customising === "home")
            customising = "";
        query = "";
        highlight = "";
        confirmFeature = "";
        const parts = (target ?? "").split("/");
        const found = Settings.findRoute(target);
        const cat = found.section ? found.category : parts[0];
        const known = categories.some(c => c.id === cat);
        stack = [];
        if (known)
            page = cat;
        if (found.section)
            highlight = `section:${found.category}/${found.section.id}`;
        else if (parts[1]?.startsWith("@"))
            highlight = `feature:${parts[1].slice(1)}`;
        if (found.page)
            push(target, {});
    }

    function push(target: string, props: var): void {
        stack = stack.concat([{
                route: target,
                props: props ?? {}
            }]);
    }

    function pop(): void {
        if (stack.length > 0)
            stack = stack.slice(0, -1);
    }

    function openLegacy(p: int, s: int): void {
        const target = legacyRoutes[`${p}/${s}`] ?? legacyRoutes[`${p}/0`] ?? "home";
        const found = Settings.findRoute(target);
        if (found.page && found.category === page && open)
            push(target, {});
        else
            show(target);
    }

    function nav(legacy: int): var {
        if (!navs[legacy]) {
            const next = Object.assign({}, navs);
            next[legacy] = navComp.createObject(root, {
                legacy
            });
            navs = next;
        }
        return navs[legacy];
    }

    function reveal(kind: string, id: string): void {
        const feature = kind === "feature" ? id : Settings.byId[id]?.feature;
        const f = Features.byId[feature];
        if (!f)
            return;
        go(f.category);
        highlight = kind === "feature" ? `feature:${id}` : id;
    }

    function format(entry: var, v: var): string {
        if (typeof v === "boolean")
            return v ? Tr.tr("On") : Tr.tr("Off");
        if (entry.type === "choice")
            return Tr.tr(entry.options.find(o => o.value === v)?.label ?? String(v));
        if (entry.type !== "int" && entry.type !== "real")
            return String(v);
        if (entry.unit === "%")
            return `${Math.round(v * 100)}%`;
        const step = entry.step ?? (entry.type === "int" ? 1 : 0.1);
        const digits = step >= 1 ? 0 : Math.min(2, String(step).split(".")[1]?.length ?? 1);
        return `${Number(v).toFixed(digits)}${entry.unit ? " " + entry.unit : ""}`;
    }

    function remember(item: var): void {
        if (undoing)
            return;
        item.time = Date.now();
        recent = [item].concat(recent.filter(r => r.key !== item.key)).slice(0, 6);
    }

    function undo(): void {
        const last = recent[0];
        if (!last)
            return;
        undoing = true;
        if (last.kind === "preset")
            Presets.undo();
        else if (last.kind === "feature")
            Features.set(last.key, last.previous);
        else
            Settings.set(last.key, last.previous);
        undoing = false;
        recent = recent.slice(1);
    }

    function toggleFeature(id: string, value: bool): void {
        const f = Features.byId[id];
        if (!f)
            return;
        if (!value && Features.dependents(id).some(d => Features.on(d))) {
            confirmFeature = id;
            return;
        }
        Features.set(id, value);
    }

    Connections {
        target: Settings

        function onChanged(id: string, value: var, previous: var): void {
            const entry = Settings.byId[id];
            if (!entry)
                return;
            const f = Features.byId[entry.feature];
            const detail = root.format(entry, value);
            root.remember({
                kind: "setting",
                key: id,
                previous,
                label: Tr.tr(entry.label),
                detail: `${Tr.tr(f?.name ?? "")} · ${detail}`,
                icon: f?.icon ?? "tune"
            });
        }
    }

    Connections {
        target: Features

        function onToggled(id: string, value: bool): void {
            const f = Features.byId[id];
            root.remember({
                kind: "feature",
                key: id,
                previous: !value,
                label: Tr.tr(f?.name ?? id),
                detail: `${Tr.tr("Modules")} · ${value ? Tr.tr("On") : Tr.tr("Off")}`,
                icon: f?.icon ?? "extension"
            });
        }
    }

    Component.onCompleted: lastPreset = Presets.atual

    Connections {
        target: Presets

        function onAtualChanged(): void {
            const id = Presets.atual;
            if (id === root.lastPreset)
                return;
            root.lastPreset = id;
            const p = Presets.lista.find(x => x.id === id);
            if (id)
                root.remember({
                    kind: "preset",
                    key: "preset",
                    label: p?.nome ?? id,
                    detail: `${Tr.tr("Presets")} · ${Tr.tr("applied")}`,
                    icon: "auto_awesome"
                });
        }
    }

    Binding {
        target: Settings
        property: "screenTarget"
        value: root.targetScreen
    }

    Component {
        id: navComp

        PageNav {}
    }

    IpcHandler {
        target: "config"

        function open(page: string): void {
            root.show(page);
        }

        function close(): void {
            root.close();
        }

        function toggle(): void {
            root.toggle();
        }

        function reveal(id: string): void {
            root.show("");
            root.reveal(Settings.byId[id] ? "setting" : "feature", id);
        }

        function search(query: string): void {
            root.show("");
            root.query = query;
        }
    }
}
