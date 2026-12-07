pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string script: `${Quickshell.shellDir}/assets/scripts/icon_themes.py`

    property list<var> themes: []
    property string active
    property var icons: ({})
    property string indexed
    property var previews: ({})

    readonly property bool everywhere: DockSettings.iconsEverywhere
    readonly property string shellTint: everywhere ? DockSettings.iconTint : "original"
    readonly property color tintColour: DockSettings.tintColour
    readonly property real shellSaturation: everywhere ? DockSettings.iconSaturation : 1

    readonly property var activeTheme: themes.find(t => t.id === active) ?? null
    readonly property string mode: DockSettings.iconVariant
    readonly property bool useLight: mode === "light" || (mode !== "dark" && Colours.currentLight)
    readonly property bool hasVariants: !!activeTheme && activeTheme.light !== activeTheme.dark
    readonly property string variant: activeTheme ? (useLight ? activeTheme.light : activeTheme.dark) : ""

    function icon(name: string, fallback: string): string {
        const path = name ? icons[name] : undefined;
        if (path)
            return `file://${path}`;
        return fallback ? Quickshell.iconPath(name ?? "", fallback) : Quickshell.iconPath(name ?? "");
    }

    function shellIcon(name: string, fallback: string): string {
        if (everywhere)
            return icon(name, fallback);
        return fallback ? Quickshell.iconPath(name ?? "", fallback) : Quickshell.iconPath(name ?? "");
    }

    function select(id: string): void {
        const theme = themes.find(t => t.id === id);
        if (!theme)
            return;
        active = id;
        const light = mode === "dark" ? theme.dark : theme.light;
        const dark = mode === "light" ? theme.light : theme.dark;
        applyProc.command = ["python3", script, "apply", light, dark, useLight ? theme.light : theme.dark];
        applyProc.running = true;
    }

    function reload(): void {
        listProc.running = true;
    }

    function preview(names: list<string>): void {
        const variants = themes.map(t => useLight ? t.light : t.dark);
        if (!variants.length || !names.length || previewProc.running)
            return;
        previewProc.command = ["python3", script, "preview", variants.join(","), names.join(",")];
        previewProc.running = true;
    }

    function previewIcon(themeId: string, name: string): string {
        const theme = themes.find(t => t.id === themeId);
        const path = theme ? previews[useLight ? theme.light : theme.dark]?.[name] : undefined;
        return path ? `file://${path}` : Quickshell.iconPath(name ?? "", "image-missing");
    }

    onModeChanged: {
        if (active)
            select(active);
    }

    onVariantChanged: {
        if (variant && variant !== indexed) {
            indexProc.command = ["python3", script, "index", variant];
            indexProc.running = true;
        }
    }

    Component.onCompleted: reload()

    Process {
        id: listProc

        command: ["python3", root.script, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    root.themes = data.themes;
                    if (!root.active)
                        root.active = data.active;
                } catch (e) {}
            }
        }
    }

    Process {
        id: indexProc

        property string target

        onCommandChanged: target = command[3] ?? ""
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.icons = JSON.parse(text);
                    root.indexed = indexProc.target;
                } catch (e) {}
            }
        }
    }

    Process {
        id: applyProc
    }

    Process {
        id: previewProc

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.previews = Object.assign({}, root.previews, JSON.parse(text));
                } catch (e) {}
            }
        }
    }
}
