pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property alias running: props.running
    readonly property alias paused: props.paused
    readonly property alias elapsed: props.elapsed
    property int refCount: 0
    property bool needsStart
    property list<string> startArgs
    property string startAudio
    property bool needsStop
    property bool needsPause

    // audio: fonte do som com -s ("" = só o som do PC; "default_input" = microfone;
    // "default_output|default_input" = os dois), via caelestia_tweaks (CAELESTIA_RECORD_AUDIO)
    function start(extraArgs = [], audio = ""): void {
        needsStart = true;
        startArgs = extraArgs;
        startAudio = audio;
        checkProc.running = true;
    }

    function stop(): void {
        needsStop = true;
        checkProc.running = true;
    }

    function togglePause(): void {
        needsPause = true;
        checkProc.running = true;
    }

    PersistentProperties {
        id: props

        property bool running: false
        property bool paused: false
        property real elapsed: 0 // Might get too large for int

        reloadableId: "recorder"
    }

    Process {
        id: checkProc

        running: true
        // Só o gravador do `caelestia record` (que sempre grava em
        // caelestia/record/recording.mp4); outros, como o replay do Vice, ficam de fora
        command: ["pgrep", "-f", "^gpu-screen-recorder .*caelestia/record/recording"]
        onExited: code => { // qmllint disable signal-handler-parameters
            const running = code === 0;

            // All CLI invocations are detached: an attached child inherits the
            // shell's stdin pipe (which made slurp hang invisibly forever) and
            // `caelestia record` blocks on its toasts / region selection, which
            // would serialize every later command behind it.
            if (running && root.needsStop) {
                Quickshell.execDetached(["caelestia", "record"]);
                props.running = false;
                props.paused = false;
                Audio.playVideoStop();
            } else if (running && root.needsPause) {
                Quickshell.execDetached(["caelestia", "record", "-p"]);
                props.paused = !props.paused;
            } else if (!running && root.needsStart) {
                Quickshell.execDetached({
                    command: ["caelestia", "record", ...root.startArgs],
                    environment: {
                        CAELESTIA_RECORD_AUDIO: root.startAudio
                    }
                });
                props.running = true;
                props.paused = false;
                props.elapsed = 0;
                Audio.playVideoRecord();
            } else if (running !== props.running) {
                // The recording was started/stopped outside the shell (e.g. via
                // keybind), or a region selection is pending/was cancelled
                props.running = running;
                props.paused = false;
                props.elapsed = 0;
            }

            root.needsStart = false;
            root.needsStop = false;
            root.needsPause = false;
        }
    }

    // Only poll while something is showing the state, i.e. the utilities drawer is open
    Timer {
        interval: 1000
        running: root.refCount > 0
        repeat: true
        triggeredOnStart: true

        onTriggered: checkProc.running = true
    }

    // Slow background poll so recordings started from a keybind still show the
    // edge record bar while nothing else holds a ref
    Timer {
        interval: 2000
        running: root.refCount === 0
        repeat: true

        onTriggered: checkProc.running = true
    }

    Connections {
        enabled: props.running && !props.paused
        function onSecondsChanged(): void {
            props.elapsed++;
        }

        target: Time // qmllint disable incompatible-type
    }
}
