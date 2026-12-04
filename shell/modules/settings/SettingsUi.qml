pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.nexus
import qs.i18n

Singleton {
    id: root

    property bool open
    property string screenName
    property string page: "home"
    property string query
    property string highlight
    property var recent: []
    property string confirmFeature
    property bool undoing
    property string lastPreset
    readonly property var nexusPages: ({
            appearance: 0,
            desktop: 1,
            bar: 0,
            panels: 6,
            media: 5,
            devices: 4,
            system: 10
        })

    readonly property var categories: [
        {
            id: "home",
            label: Tr.tr("Home"),
            description: Tr.tr("Overview, presets and recent changes"),
            icon: "home"
        },
        {
            id: "appearance",
            label: Tr.tr("Appearance"),
            description: Tr.tr("Wallpaper, colors, transparency and motion"),
            icon: "palette"
        },
        {
            id: "desktop",
            label: Tr.tr("Desktop"),
            description: Tr.tr("Widgets, parallax and wallpaper extras"),
            icon: "wallpaper"
        },
        {
            id: "bar",
            label: Tr.tr("Bar"),
            description: Tr.tr("Workspaces, music and bar items"),
            icon: "side_navigation"
        },
        {
            id: "panels",
            label: Tr.tr("Panels"),
            description: Tr.tr("Dashboard, dock, launcher and other panels"),
            icon: "dashboard"
        },
        {
            id: "media",
            label: Tr.tr("Media"),
            description: Tr.tr("Players, music island and lyrics"),
            icon: "graphic_eq"
        },
        {
            id: "devices",
            label: Tr.tr("Devices"),
            description: Tr.tr("Phone, alerts and sharing"),
            icon: "devices"
        },
        {
            id: "system",
            label: Tr.tr("System"),
            description: Tr.tr("Services, game panel and integrations"),
            icon: "settings"
        },
        {
            id: "modules",
            label: Tr.tr("Modules"),
            description: Tr.tr("Turn whole features on or off"),
            icon: "extension",
            separated: true
        }
    ]

    readonly property var results: query.trim() === "" ? [] : Settings.search(query, 40)

    function openFirst(): void {
        const r = results[0];
        if (r)
            reveal(r.kind, r.id);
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
        query = "";
        confirmFeature = "";
    }

    function toggle(): void {
        if (open)
            close();
        else
            show("");
    }

    function go(target: string): void {
        query = "";
        highlight = "";
        confirmFeature = "";
        page = target;
    }

    function reveal(kind: string, id: string): void {
        const feature = kind === "feature" ? id : Settings.byId[id]?.feature;
        const f = Features.byId[feature];
        if (!f)
            return;
        go(f.category);
        highlight = kind === "feature" ? `feature:${id}` : id;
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

    function openNexus(category: string): void {
        close();
        WindowFactory.openPage(nexusPages[category] ?? 0, -1);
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
            let detail = typeof value === "boolean" ? (value ? Tr.tr("On") : Tr.tr("Off")) : `${value}${entry.unit ? " " + entry.unit : ""}`;
            if (entry.type === "choice")
                detail = Tr.tr(entry.options.find(o => o.value === value)?.label ?? detail);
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
