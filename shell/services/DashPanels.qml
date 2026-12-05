pragma Singleton

import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import qs.services
import qs.i18n

Singleton {
    id: root

    readonly property int maxPerPage: 6
    readonly property string keybindsPath: `${Quickshell.env("HOME")}/.config/eclipse/hypr-dashboard.lua`

    readonly property var registry: [
        {
            id: "dash",
            icon: "dashboard",
            label: Tr.tr("Dashboard")
        },
        {
            id: "media",
            icon: "queue_music",
            label: Tr.tr("Media")
        },
        {
            id: "performance",
            icon: "speed",
            label: Tr.tr("Performance")
        },
        {
            id: "elo",
            icon: "smartphone",
            label: Tr.tr("Elo")
        },
        {
            id: "weather",
            icon: "cloud",
            label: Tr.tr("Weather")
        },
        {
            id: "terminal",
            icon: "terminal",
            label: Tr.tr("Terminal")
        },
        {
            id: "mixer",
            icon: "graphic_eq",
            label: Tr.tr("Equalizer")
        },
        {
            id: "stopwatch",
            icon: "timer",
            label: Tr.tr("Stopwatch")
        },
        {
            id: "todo",
            icon: "checklist",
            label: Tr.tr("To-do")
        },
        {
            id: "notes",
            icon: "sticky_note_2",
            label: Tr.tr("Notes")
        }
    ]

    readonly property var byId: {
        const out = {};
        for (const p of registry)
            out[p.id] = p;
        return out;
    }

    readonly property var legacyPage: [
        ["dash", Config.dashboard.showDashboard],
        ["media", Config.dashboard.showMedia],
        ["performance", Config.dashboard.showPerformance],
        ["elo", ShellExtras.dashElo],
        ["weather", Config.dashboard.showWeather],
        ["terminal", Config.dashboard.showTerminal]
    ].filter(x => x[1]).map(x => x[0])

    readonly property var active: sanitise(ShellExtras.dashPages?.length ? ShellExtras.dashPages : (legacyPage.length ? legacyPage : ["dash"]).concat(["mixer", "stopwatch", "todo", "notes"]))
    readonly property var pages: {
        const out = [];
        for (let i = 0; i < active.length; i += maxPerPage)
            out.push(active.slice(i, i + maxPerPage));
        return out;
    }
    readonly property var used: active
    readonly property int hoverPage: Math.max(0, Math.min(ShellExtras.dashHoverPage, pages.length - 1))
    readonly property var keys: pages.map((_, i) => ShellExtras.dashPageKeys?.[i] ?? "")

    function sanitise(list: var): var {
        const flat = [].concat(...Array.from(list ?? []).map(x => typeof x === "string" ? [x] : Array.from(x ?? [])));
        const seen = {};
        const out = [].concat(...flat.map(id => id === "focus" ? ["stopwatch", "todo", "notes"] : [id])).filter(id => byId[id] && !seen[id] && (seen[id] = true));
        return out.length ? out : ["dash"];
    }

    function pageOf(id: string): int {
        const i = active.indexOf(id);
        return i < 0 ? -1 : Math.floor(i / maxPerPage);
    }

    function save(next: var): void {
        const clean = sanitise(next);
        const count = Math.ceil(clean.length / maxPerPage);
        ShellExtras.dashPages = clean;
        ShellExtras.dashPageKeys = keys.slice(0, count);
        if (ShellExtras.dashHoverPage >= count)
            ShellExtras.dashHoverPage = 0;
    }

    function add(id: string): void {
        if (!active.includes(id))
            save(active.concat([id]));
    }

    function remove(id: string): void {
        if (active.length > 1)
            save(active.filter(x => x !== id));
    }

    function shift(id: string, by: int): void {
        const list = active.slice();
        const from = list.indexOf(id);
        if (from < 0)
            return;
        const to = Math.max(0, Math.min(list.length - 1, from + by));
        list.splice(from, 1);
        list.splice(to, 0, id);
        save(list);
    }

    function setKey(page: int, key: string): void {
        const k = keys.slice();
        k[page] = key;
        ShellExtras.dashPageKeys = k;
    }

    function setHover(page: int): void {
        if (page < 0) {
            GlobalConfig.dashboard.showOnHover = false;
        } else {
            GlobalConfig.dashboard.showOnHover = true;
            ShellExtras.dashHoverPage = page;
        }
        GlobalConfig.save();
    }

    function toggle(page: int): void {
        if (page < 0 || page >= pages.length)
            return;
        const s = ShellState.forActive();
        if (s.dashboard && s.dashboardPage === page) {
            s.dashboard = false;
            return;
        }
        s.dashboardPage = page;
        s.dashboard = true;
    }

    function keybindsLua(): string {
        const lines = [];
        keys.forEach((key, i) => {
            if (key && key.trim())
                lines.push(`pcall(hl.bind, ${JSON.stringify(key)}, hl.dsp.global("eclipse:dashPage${i + 1}"))`);
        });
        return lines.join("\n") + "\n";
    }

    function syncKeybinds(): void {
        const text = keybindsLua();
        if (CUtils.fileExists(keybindsPath) && CUtils.readFile(keybindsPath) === text)
            return;
        CUtils.writeFile(keybindsPath, text);
        Quickshell.execDetached(["hyprctl", "reload"]);
    }

    onKeysChanged: syncKeybinds()
    Component.onCompleted: syncKeybinds()
}
