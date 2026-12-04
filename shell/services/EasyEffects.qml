pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse

Singleton {
    id: root

    readonly property string presetDir: `${Quickshell.env("HOME")}/.local/share/easyeffects/output`
    readonly property string eqPreset: "Eclipse"

    property bool running: false
    property bool bypass: false
    property string activePreset: ""
    property list<string> presets: []

    readonly property var freqs: [32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    readonly property var groups: ({
            bass: [0, 1, 2],
            mid: [3, 4, 5, 6],
            treble: [7, 8, 9]
        })
    property var gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property var bands: [true, true, true, true, true, true, true, true, true, true]

    readonly property real bass: average("bass")
    readonly property real mid: average("mid")
    readonly property real treble: average("treble")
    readonly property bool flat: gains.every(g => g === 0)

    readonly property var curves: [
        {
            id: "flat",
            label: "Flat",
            gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
        },
        {
            id: "bass",
            label: "Bass boost",
            gains: [6, 5, 4, 2, 0, 0, 0, 0, 0, 0]
        },
        {
            id: "voice",
            label: "Voice",
            gains: [-3, -2, -1, 0, 2, 3, 3, 2, 0, -1]
        },
        {
            id: "treble",
            label: "Treble boost",
            gains: [0, 0, 0, 0, 0, 1, 2, 4, 5, 6]
        },
        {
            id: "loudness",
            label: "Loudness",
            gains: [5, 4, 2, 0, -1, -1, 0, 2, 4, 5]
        }
    ]

    function refresh(): void {
        runningProc.running = true;
    }

    function start(): void {
        Quickshell.execDetached(["easyeffects", "--service-mode", "-w"]);
        startTimer.restart();
    }

    function openApp(): void {
        Quickshell.execDetached(["easyeffects"]);
    }

    function setBypass(on: bool): void {
        bypass = on;
        Quickshell.execDetached(["easyeffects", "-b", on ? "1" : "2"]);
    }

    function loadPreset(name: string): void {
        activePreset = name;
        Quickshell.execDetached(["easyeffects", "-l", name]);
    }

    function cleanName(name: string): string {
        return name.replace(/[\/\\]/g, "").replace(/^\.+/, "").trim();
    }

    function savePreset(name: string): bool {
        const clean = cleanName(name);
        if (!clean || clean === eqPreset)
            return false;
        if (!CUtils.writeFile(`${presetDir}/${clean}.json`, presetText()))
            return false;
        listProc.running = true;
        if (running)
            loadPreset(clean);
        return true;
    }

    function removePreset(name: string): void {
        const clean = cleanName(name);
        if (!clean || clean === eqPreset)
            return;
        Quickshell.execDetached(["rm", "-f", "--", `${presetDir}/${clean}.json`]);
        presets = presets.filter(p => p !== clean);
        if (activePreset === clean)
            loadPreset(eqPreset);
    }

    function average(group: string): real {
        const idx = groups[group];
        return Math.round(idx.reduce((a, i) => a + gains[i], 0) / idx.length * 2) / 2;
    }

    function setGain(index: int, gain: real): void {
        const next = gains.slice();
        next[index] = Math.max(-12, Math.min(12, Math.round(gain * 2) / 2));
        gains = next;
        writeTimer.restart();
    }

    function toggleBand(index: int): void {
        const next = bands.slice();
        next[index] = !next[index];
        bands = next;
        writeTimer.restart();
    }

    function setGains(list: var): void {
        gains = freqs.map((_, i) => Math.max(-12, Math.min(12, Number(list[i] ?? 0))));
        writeTimer.restart();
    }

    function setEq(group: string, gain: real): void {
        const next = gains.slice();
        for (const i of groups[group])
            next[i] = Math.max(-12, Math.min(12, Math.round(gain * 2) / 2));
        gains = next;
        writeTimer.restart();
    }

    function resetEq(): void {
        setGains([]);
    }

    function bandJson(freq: real, gain: real, type: string, on: bool): var {
        return {
            frequency: freq,
            gain: gain,
            mode: "RLC (BT)",
            mute: !on,
            q: 1.41,
            slope: "x1",
            solo: false,
            type: type,
            width: 4.0
        };
    }

    function presetText(): string {
        const ch = {};
        freqs.forEach((f, i) => ch[`band${i}`] = bandJson(f, gains[i], i === 0 ? "Lo-shelf" : i === freqs.length - 1 ? "Hi-shelf" : "Bell", bands[i] !== false));
        return JSON.stringify({
            output: {
                blocklist: [],
                plugins_order: ["equalizer#0"],
                "equalizer#0": {
                    bypass: false,
                    "input-gain": 0,
                    "output-gain": 0,
                    mode: "IIR",
                    "num-bands": root.freqs.length,
                    "split-channels": false,
                    left: ch,
                    right: ch
                }
            }
        }, null, 2);
    }

    Timer {
        id: writeTimer

        interval: 400
        onTriggered: {
            eqFile.setText(root.presetText());
            if (root.running)
                root.loadPreset(root.eqPreset);
        }
    }

    Timer {
        id: startTimer

        interval: 2500
        onTriggered: root.refresh()
    }

    FileView {
        id: eqFile

        path: `${root.presetDir}/${root.eqPreset}.json`
        blockWrites: false
        atomicWrites: true
        onLoaded: {
            try {
                const eq = JSON.parse(text()).output["equalizer#0"];
                const n = eq["num-bands"];
                const band = i => eq.left[`band${i}`]?.gain ?? 0;
                if (n === root.freqs.length) {
                    root.gains = root.freqs.map((_, i) => band(i));
                    root.bands = root.freqs.map((_, i) => !eq.left[`band${i}`]?.mute);
                }
                else if (n === 3)
                    root.gains = root.freqs.map((_, i) => band(i < 3 ? 0 : i < 7 ? 1 : 2));
            } catch (e) {}
        }
    }

    Process {
        id: runningProc

        command: ["pgrep", "-x", "easyeffects"]
        onExited: code => { // qmllint disable signal-handler-parameters
            root.running = code === 0;
            listProc.running = true;
            if (root.running) {
                bypassProc.running = true;
                activeProc.running = true;
            }
        }
    }

    Process {
        id: bypassProc

        command: ["easyeffects", "-b", "3"]
        stdout: StdioCollector {
            onStreamFinished: root.bypass = text.trim() === "1"
        }
    }

    Process {
        id: activeProc

        command: ["easyeffects", "-a", "output"]
        stdout: StdioCollector {
            onStreamFinished: root.activePreset = text.trim()
        }
    }

    Process {
        id: listProc

        command: ["find", root.presetDir, "-maxdepth", "1", "-name", "*.json", "-printf", "%f\\n"]
        stdout: StdioCollector {
            onStreamFinished: {
                const names = text.split("\n").filter(n => n.endsWith(".json")).map(n => n.slice(0, -5));
                names.sort((a, b) => a === root.eqPreset ? -1 : b === root.eqPreset ? 1 : a.localeCompare(b));
                root.presets = names;
            }
        }
    }
}
