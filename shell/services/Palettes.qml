pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property list<string> roles: ["primary", "secondary", "tertiary", "neutral"]

    property var list: ({})
    property var previewSeeds: null
    property bool previewing
    property bool previewTint: true

    function tints(id: string): bool {
        return id === "custom" && previewing ? previewTint : list[id]?.tint !== false;
    }

    function nameOf(id: string): string {
        return list[id]?.name ?? "";
    }

    function args(seeds: var): list<string> {
        const flags = { primary: "-p", secondary: "-s", tertiary: "-t", neutral: "-b" };
        const out = [];
        for (const role of roles)
            if (seeds[role])
                out.push(flags[role], seeds[role]);
        return out;
    }

    function refresh(): void {
        listProc.running = true;
    }

    function save(title: string, seeds: var, id: string, tint: bool): void {
        previewDelay.stop();
        previewSeeds = null;
        saveProc.command = ["eclipse", "scheme", "save", title, ...(id ? ["--id", id] : []), "--apply", ...(tint ? [] : ["--no-tint"]), ...args(seeds)];
        saveProc.running = true;
    }

    function remove(id: string): void {
        removeProc.command = ["eclipse", "scheme", "remove", id];
        removeProc.running = true;
    }

    function apply(id: string): void {
        Quickshell.execDetached(["eclipse", "scheme", "set", "-n", id, "-f", "default"]);
    }

    function preview(seeds: var): void {
        if (!seeds?.primary)
            return;
        previewSeeds = seeds;
        previewDelay.restart();
    }

    function stopPreview(): void {
        previewDelay.stop();
        previewSeeds = null;
        if (previewing) {
            previewing = false;
            Colours.showPreview = false;
        }
    }

    Component.onCompleted: listProc.running = true

    Connections {
        target: Colours

        function onSchemeChanged(): void {
            root.refresh();
        }
    }

    Timer {
        id: previewDelay

        interval: 180
        onTriggered: {
            if (previewProc.running) {
                restart();
                return;
            }
            previewProc.command = ["eclipse", "scheme", "preview", ...root.args(root.previewSeeds)];
            previewProc.running = true;
        }
    }

    Process {
        id: listProc

        command: ["eclipse", "scheme", "palettes"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.list = JSON.parse(text);
                } catch (e) {
                    root.list = {};
                }
            }
        }
    }

    Process {
        id: previewProc

        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.previewSeeds)
                    return;
                let data;
                try {
                    data = JSON.parse(text);
                } catch (e) {
                    return;
                }
                const mode = Colours.currentLight ? "light" : "dark";
                Colours.load(JSON.stringify({ name: "custom", flavour: "default", variant: Colours.variant, mode, colours: data[mode] }), true);
                Colours.showPreview = true;
                root.previewing = true;
            }
        }
    }

    Process {
        id: saveProc

        onExited: {
            root.refresh();
            settle.restart();
        }
    }

    Timer {
        id: settle

        interval: 400
        onTriggered: root.stopPreview()
    }

    Process {
        id: removeProc

        onExited: root.refresh()
    }
}
