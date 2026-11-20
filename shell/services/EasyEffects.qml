pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// EasyEffects 8 pela linha de comando: liga/desliga (bypass), presets de saída
// e um equalizador rápido de 3 bandas que vive no preset próprio "Eclipse".
// Só consulta o app quando alguém pede (refresh), nada roda em segundo plano.
Singleton {
    id: root

    readonly property string presetDir: `${Quickshell.env("HOME")}/.local/share/easyeffects/output`
    readonly property string eqPreset: "Eclipse"

    property bool running: false
    property bool bypass: false
    property string activePreset: ""
    property list<string> presets: []

    // ganhos em dB (graves 100 Hz shelf, médios 1 kHz bell, agudos 8 kHz shelf)
    property real bass: 0
    property real mid: 0
    property real treble: 0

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

    function setEq(band: string, gain: real): void {
        root[band] = Math.round(gain * 2) / 2;
        writeTimer.restart();
    }

    function resetEq(): void {
        bass = mid = treble = 0;
        writeTimer.restart();
    }

    function bandJson(freq: real, gain: real, type: string): var {
        return {
            frequency: freq,
            gain: gain,
            mode: "RLC (BT)",
            mute: false,
            q: 0.7,
            slope: "x1",
            solo: false,
            type: type,
            width: 4.0
        };
    }

    function presetText(): string {
        const ch = {
            band0: bandJson(100, bass, "Lo-shelf"),
            band1: bandJson(1000, mid, "Bell"),
            band2: bandJson(8000, treble, "Hi-shelf")
        };
        return JSON.stringify({
            output: {
                blocklist: [],
                plugins_order: ["equalizer#0"],
                "equalizer#0": {
                    bypass: false,
                    "input-gain": 0,
                    "output-gain": 0,
                    mode: "IIR",
                    "num-bands": 3,
                    "split-channels": false,
                    left: ch,
                    right: ch
                }
            }
        }, null, 2);
    }

    // espera parar de mexer: recarregar o preset a cada passo do slider estala o som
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
                const eq = JSON.parse(text()).output["equalizer#0"].left;
                root.bass = eq.band0.gain;
                root.mid = eq.band1.gain;
                root.treble = eq.band2.gain;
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
