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
    readonly property int maxPages: 4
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
            id: "focus",
            icon: "timer",
            label: Tr.tr("Focus")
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

    readonly property var pages: sanitise(ShellExtras.dashPages?.length ? ShellExtras.dashPages : [legacyPage.length ? legacyPage : ["dash"], ["mixer", "focus"]])
    readonly property var used: [].concat(...pages)
    readonly property int hoverPage: Math.max(0, Math.min(ShellExtras.dashHoverPage, pages.length - 1))
    readonly property var keys: pages.map((_, i) => ShellExtras.dashPageKeys?.[i] ?? "")

    function sanitise(list: var): var {
        const seen = {};
        const out = [];
        for (const page of list ?? []) {
            const clean = (page ?? []).filter(id => byId[id] && !seen[id] && (seen[id] = true)).slice(0, maxPerPage);
            if (clean.length)
                out.push(clean);
        }
        return out.length ? out.slice(0, maxPages) : [["dash"]];
    }

    function pageOf(id: string): int {
        return pages.findIndex(p => p.includes(id));
    }

    function save(next: var, nextKeys: var): void {
        const clean = sanitise(next);
        const k = (nextKeys ?? keys).slice(0, clean.length);
        ShellExtras.dashPages = clean;
        ShellExtras.dashPageKeys = k;
        if (ShellExtras.dashHoverPage >= clean.length)
            ShellExtras.dashHoverPage = 0;
    }

    function move(id: string, page: int): void {
        const next = pages.map(p => p.filter(x => x !== id));
        if (page >= 0) {
            while (next.length <= page)
                next.push([]);
            if (next[page].length >= maxPerPage)
                return;
            next[page].push(id);
        }
        const k = keys.slice();
        const kept = [];
        next.forEach((p, i) => {
            if (p.length)
                kept.push(k[i] ?? "");
        });
        save(next, kept);
    }

    function shift(id: string, by: int): void {
        const page = pageOf(id);
        if (page < 0)
            return;
        const next = pages.map(p => p.slice());
        const list = next[page];
        const from = list.indexOf(id);
        const to = Math.max(0, Math.min(list.length - 1, from + by));
        list.splice(from, 1);
        list.splice(to, 0, id);
        save(next);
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
