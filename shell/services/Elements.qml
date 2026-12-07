pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config

Singleton {
    id: root

    readonly property var schemas: ({
            visualizer: read("visualizer"),
            lyrics: read("lyrics")
        })

    property alias visualizer: adapter.visualizer
    property alias lyrics: adapter.lyrics

    readonly property var vis: resolved("visualizer", visualizer)
    readonly property var lyr: resolved("lyrics", lyrics)

    function read(name: string): var {
        try {
            return JSON.parse(CUtils.readFile(Quickshell.shellPath(`modules/background/options/${name}.json`)));
        } catch (e) {
            console.warn("Elements: unreadable options for", name, e);
            return [];
        }
    }

    function resolved(name: string, values: var): var {
        const out = {};
        for (const e of schemas[name] ?? [])
            out[e.key] = values?.[e.key] ?? e.default;
        return out;
    }

    function set(name: string, key: string, value: var): void {
        const next = Object.assign({}, adapter[name] ?? {});
        if (value === undefined)
            delete next[key];
        else
            next[key] = value;
        adapter[name] = next;
    }

    function lyricsConfig(): var {
        const o = lyr;
        return {
            scale: o.scale,
            style: o.style,
            width: o.width,
            alignment: o.alignment,
            invertColors: o.invertColors,
            autoHideTiled: o.autoHideTiled,
            autoHideFullscreen: o.autoHideFullscreen,
            background: {
                enabled: o.background,
                blur: o.backgroundBlur,
                opacity: o.backgroundOpacity
            },
            shadow: {
                enabled: o.shadow,
                opacity: o.shadowOpacity,
                blur: o.shadowBlur
            },
            options: {
                lineCount: Number(o.lineCount),
                verticalAnchor: o.verticalAnchor,
                fontFamily: o.fontFamily,
                fontWeight: o.fontWeight,
                activeColor: o.activeColor,
                unsungColor: o.unsungColor,
                inactiveColor: o.inactiveColor,
                glowStrength: o.glowStrength,
                secondaryTextMode: o.secondaryTextMode,
                wordLift: o.wordLift,
                depthBlur: o.depthBlur,
                fadeEdges: o.fadeEdges,
                showInstrumentalDots: o.showInstrumentalDots,
                showBackingVocals: o.showBackingVocals,
                duetOppositeAlign: o.duetOppositeAlign,
                lineSyncedSweep: o.lineSyncedSweep
            }
        };
    }

    function seed(): void {
        if (adapter.seeded)
            return;
        const old = GlobalConfig.background.desktopLyrics;
        const values = {
            scale: old.scale,
            style: old.style,
            width: old.width,
            alignment: old.alignment,
            invertColors: old.invertColors,
            autoHideTiled: old.autoHideTiled,
            autoHideFullscreen: old.autoHideFullscreen,
            background: old.background.enabled,
            backgroundBlur: old.background.blur,
            backgroundOpacity: old.background.opacity,
            shadow: old.shadow.enabled,
            shadowOpacity: old.shadow.opacity,
            shadowBlur: old.shadow.blur
        };
        const o = old.options || {};
        for (const k of Object.keys(o))
            values[k] = k === "lineCount" ? String(o[k]) : o[k];
        adapter.lyrics = values;
        adapter.visualizer = {
            autoHide: GlobalConfig.background.visualiser.autoHide,
            renderer: GlobalConfig.background.visualiser.renderer
        };
        adapter.seeded = true;
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/elements.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoaded: root.seed()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                root.seed();
                writeAdapter();
            }
        }

        JsonAdapter {
            id: adapter

            property bool seeded: false
            property var visualizer: ({})
            property var lyrics: ({})
        }
    }
}
