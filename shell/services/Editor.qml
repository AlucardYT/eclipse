pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Eclipse.Config
import qs.services
import qs.i18n

Singleton {
    id: root

    readonly property var pages: ["home", "widget", "wallpaper", "bar", "dock", "dashboard", "add", "elements", "visualizer", "lyrics", "wallbeat", "parallax", "lock", "shell"]
    readonly property var parents: ({
            visualizer: "elements",
            lyrics: "elements",
            wallbeat: "elements",
            parallax: "elements"
        })
    readonly property var aliases: ({
            estilo: "shell",
            papel: "wallpaper",
            widgets: "add",
            barra: "bar",
            elementos: "elements",
            bloqueio: "lock"
        })

    property bool active: false
    property string monitor: ""
    property string page: "home"
    property string barItem: ""
    property real openProgress: active ? 1 : 0
    readonly property bool shown: active || openProgress > 0.001

    property string previousWorkspace: ""

    property bool panelOpen: true
    // The options panel only comes out when there is something to show in it: a page
    // picked in the menu or a widget picked on the desktop. The start page has none.
    readonly property bool inspecting: panelOpen && page !== "home"
    property real openness: inspecting ? 1 : 0

    readonly property real panelWidth: 420
    readonly property int margin: 24
    readonly property int barHeight: 56
    readonly property int topStrip: margin * 2 + barHeight
    readonly property int bottomStrip: margin

    // The menu on the left, as in Configurações. It folds to icons on narrow screens,
    // and while the panel is out, so the preview keeps its room; the top bar still
    // names the page.
    property real railOpenness: inspecting ? 0 : 1

    function railWidth(w: real): real {
        return w < 1600 ? 88 : 88 + 200 * railOpenness;
    }

    // Everything the menu, the top bar and the panel banner say about a page.
    readonly property var pageInfo: ({
            home: {
                icon: "space_dashboard",
                label: Tr.tr("Home"),
                text: Tr.tr("Click anything on the screen to change it"),
                group: ""
            },
            add: {
                icon: "widgets",
                label: Tr.tr("Widgets"),
                text: Tr.tr("Click to place it or drag it into position"),
                group: Tr.tr("Desktop")
            },
            elements: {
                icon: "graphic_eq",
                label: Tr.tr("Elements"),
                text: Tr.tr("What lives on the wallpaper"),
                group: Tr.tr("Desktop")
            },
            wallpaper: {
                icon: "wallpaper",
                label: Tr.tr("Wallpaper"),
                text: Tr.tr("The background and its effects"),
                group: Tr.tr("Desktop")
            },
            bar: {
                icon: "side_navigation",
                label: Tr.tr("Bar"),
                text: Tr.tr("Drag items between zones; click one for its options"),
                group: Tr.tr("Panels")
            },
            dock: {
                icon: "dock_to_bottom",
                label: Tr.tr("Dock"),
                text: Tr.tr("Edge, behaviour and icons"),
                group: Tr.tr("Panels")
            },
            dashboard: {
                icon: "dashboard",
                label: Tr.tr("Dashboard"),
                text: Tr.tr("Where it opens and what each page shows"),
                group: Tr.tr("Panels")
            },
            shell: {
                icon: "palette",
                label: Tr.tr("Main"),
                text: Tr.tr("Colors and the look of everything"),
                group: Tr.tr("Look")
            },
            lock: {
                icon: "lock",
                label: Tr.tr("Lock Screen"),
                text: Tr.tr("Tap a card to see only its options"),
                group: Tr.tr("Look")
            },
            visualizer: {
                icon: "graphic_eq",
                label: Tr.tr("Visualizer"),
                text: Tr.tr("Reacts to the sound that is playing")
            },
            lyrics: {
                icon: "lyrics",
                label: Tr.tr("Lyrics"),
                text: Tr.tr("Synced lyrics for what's playing")
            },
            wallbeat: {
                icon: "graphic_eq",
                label: Tr.tr("Wallpaper to the beat"),
                text: Tr.tr("Background pulses with the bass")
            },
            parallax: {
                icon: "3d_rotation",
                label: Tr.tr("Parallax"),
                text: Tr.tr("Background slides between workspaces")
            },
            widget: {
                icon: "widgets",
                label: Tr.tr("Widget"),
                text: Tr.tr("Widget")
            }
        })
    // The menu, in order; the pages that hang off another page are not in it.
    readonly property var menu: ["home", "add", "elements", "wallpaper", "bar", "dock", "dashboard", "shell", "lock"]
    readonly property real radiusValue: Tokens.rounding.extraLarge * 1.4
    readonly property color bgColor: Colours.palette.m3surfaceContainerLow

    // Each page takes one of the scheme's colour roles, like the areas of Configurações,
    // so the toolbar tab and the panel banner of a page always share a colour.
    readonly property var roles: ({
            home: "primary",
            widget: "primary",
            wallpaper: "primary",
            bar: "primary",
            dock: "primary",
            dashboard: "primary",
            add: "tertiary",
            elements: "tertiary",
            visualizer: "tertiary",
            lyrics: "tertiary",
            wallbeat: "tertiary",
            parallax: "tertiary",
            lock: "secondary",
            shell: "secondary"
        })
    readonly property bool tinted: Settings.get("settings.categoryColors") ?? true
    readonly property color accent: paint(page, "")
    readonly property color onAccent: paint(page, "on")
    readonly property color accentContainer: paint(page, "container")
    readonly property color onAccentContainer: paint(page, "onContainer")

    // part: "" (the colour), "on" (ink on it), "container", "onContainer".
    function paint(name: string, part: string): color {
        const r = tinted ? (roles[name] ?? "primary") : "primary";
        const R = r.charAt(0).toUpperCase() + r.slice(1);
        const key = part === "on" ? `m3on${R}` : part === "container" ? `m3${r}Container` : part === "onContainer" ? `m3on${R}Container` : `m3${r}`;
        return Colours.palette[key];
    }

    function resolve(name: string): string {
        const p = aliases[name] ?? name;
        return pages.includes(p) ? p : "";
    }

    function show(name: string): void {
        const p = resolve(name);
        if (!p)
            return;
        if (p !== "widget" && Widgets.selectedId)
            Widgets.selecionar([], "");
        if (p !== "bar")
            barItem = "";
        page = p;
        panelOpen = true;
    }

    function back(): void {
        show(parents[page] ?? "home");
    }

    function open(name: string, screenName: string): void {
        const m = screenName || Hypr.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        if (!active) {
            root.monitor = m;
            root.page = "home";
            const ws = Hypr.focusedWorkspace;
            if (ws && Hypr.focusedMonitor?.name === m && (ws.toplevels?.values?.length ?? 0) > 0 && !ws.name.startsWith("special:")) {
                previousWorkspace = String(ws.id);
                const occupied = new Set(Hypr.toplevels.values.map(t => t.workspace?.id).filter(i => i !== undefined));
                for (const w of Hyprland.workspaces.values)
                    if (w.monitor && w.monitor.name !== m)
                        occupied.add(w.id);
                let free = 0;
                for (let i = 1; i <= 20 && !free; i++)
                    if (!occupied.has(i))
                        free = i;
                if (free)
                    Hypr.focusWorkspace(free);
                else
                    previousWorkspace = "";
            } else {
                previousWorkspace = "";
            }
        }
        if (active && m && m !== root.monitor) {
            const previous = screenState();
            if (previous)
                previous.dock = false;
            root.monitor = m;
        }
        active = true;
        Widgets.editInEditor(root.monitor);
        const st = screenState();
        if (st)
            st.dock = true;
        if (name)
            show(name);
    }

    function close(): void {
        if (!active)
            return;
        active = false;
        Widgets.stopEditing();
        const st = screenState();
        if (st) {
            st.dock = false;
            if (page === "dashboard")
                st.dashboard = false;
        }
        if (previousWorkspace) {
            Hypr.focusWorkspace(previousWorkspace);
            previousWorkspace = "";
        }
    }

    function toggle(name: string): void {
        const p = resolve(name);
        if (active && (!p || p === page))
            close();
        else
            open(name, "");
    }

    function screenState(): var {
        const s = Quickshell.screens.find(s => s.name === root.monitor);
        return s ? ShellState.forScreen(s) : null;
    }

    function barZone(screenName: string): int {
        const cfg = GlobalConfig.forScreen(screenName);
        return Visibilities.barFor(screenName)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + cfg.border.thickness);
    }

    // The free box between the menu, the top bar and the panel, at full openness.
    function stage(w: real, h: real, openness: real): var {
        const left = root.margin * 2 + railWidth(w);
        const right = w - root.margin - (root.panelWidth + root.margin) * openness;
        return {
            x: left,
            y: root.topStrip,
            w: Math.max(100, right - left),
            h: Math.max(100, h - root.topStrip - root.bottomStrip)
        };
    }

    function cardScale(w: real, h: real): real {
        const b = stage(w, h, 1);
        return Math.min(1, b.w / w, b.h / h);
    }

    function geometry(screenName: string, w: real, h: real): var {
        const p = screenName === root.monitor ? root.openProgress : 0;
        if (p <= 0 || w <= 0 || h <= 0)
            return {
                x: 0,
                y: 0,
                s: 1,
                p: 0
            };
        const b = stage(w, h, root.openness);
        const s = Math.min(b.w / w, b.h / h);
        const cx = b.x + (b.w - w * s) / 2;
        const cy = b.y + (b.h - h * s) / 2;
        return {
            x: cx * p,
            y: cy * p,
            s: 1 + (s - 1) * p,
            p
        };
    }

    function toCard(screenName: string, w: real, h: real, px: real, py: real): point {
        const g = geometry(screenName, w, h);
        return Qt.point((px - g.x) / (w * g.s), (py - g.y) / (h * g.s));
    }

    onPageChanged: {
        const st = screenState();
        if (st && active)
            st.dashboard = page === "dashboard";
    }

    Connections {
        target: Widgets

        function onSelectedIdChanged(): void {
            if (Widgets.selectedId)
                root.page = "widget";
            else if (root.page === "widget")
                root.page = "home";
        }
    }

    Behavior on openness {
        NumberAnimation {
            duration: Math.round(380 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }

    Behavior on railOpenness {
        NumberAnimation {
            duration: Math.round(380 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }

    Behavior on openProgress {
        NumberAnimation {
            duration: Math.round((root.active ? 520 : 260) * Sunrice.motion.spatialScale)
            easing: root.active ? Tokens.anim.emphasizedDecel : Tokens.anim.emphasizedAccel
        }
    }

    IpcHandler {
        target: "editor"

        function open(page: string): void {
            root.open(page, "");
        }

        function openOn(page: string, monitor: string): void {
            root.open(page, monitor);
        }

        function close(): void {
            root.close();
        }

        function toggle(): void {
            root.toggle("");
        }
    }
}
