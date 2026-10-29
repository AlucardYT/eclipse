pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import qs.services
import qs.utils

Singleton {
    id: root

    readonly property alias running: props.running
    readonly property alias paused: props.paused
    readonly property alias elapsed: props.elapsed
    // Última gravação terminada (o card de utilitários mostra pasta/apagar/fechar até ser dispensada)
    readonly property alias finishedPath: props.finishedPath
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

    function dismissFinished(): void {
        props.finishedPath = "";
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
        property string finishedPath: ""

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
                findFinished.restart();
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
                props.finishedPath = "";
                Audio.playVideoRecord();
            } else if (running !== props.running) {
                // The recording was started/stopped outside the shell (e.g. via
                // keybind), or a region selection is pending/was cancelled
                if (running)
                    props.finishedPath = "";
                else if (props.elapsed > 0)
                    findFinished.restart();
                props.running = running;
                props.paused = false;
                props.elapsed = 0;
            }

            root.needsStart = false;
            root.needsStop = false;
            root.needsPause = false;
        }
    }

    // `caelestia record` ainda move o arquivo pra pasta de gravações depois de parar
    Timer {
        id: findFinished

        interval: 1500
        onTriggered: lastProc.running = true
    }

    Process {
        id: lastProc

        command: ["sh", "-c", "ls -1t \"$1\"/recording_*.mp4 2>/dev/null | head -n1", "_", Paths.recsdir]
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.trim();
                if (path)
                    props.finishedPath = path;
            }
        }
    }

    // Se a gravação terminada for apagada/movida por fora, o card some
    Process {
        id: existsProc

        command: ["test", "-e", props.finishedPath]
        onExited: code => { // qmllint disable signal-handler-parameters
            if (code !== 0)
                props.finishedPath = "";
        }
    }

    // Only poll while something is showing the state, i.e. the utilities drawer is open
    Timer {
        interval: 1000
        running: root.refCount > 0
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            checkProc.running = true;
            if (props.finishedPath && !props.running)
                existsProc.running = true;
        }
    }

    // Gravação iniciada por atalho (fora da shell) ainda precisa mostrar a barra de
    // gravação. O `caelestia record` grava sempre em record/recording.mp4 e move o
    // arquivo ao parar, então basta ver se ele existe (um stat, sem processo) e só
    // confirmar com o pgrep quando isso muda. Antes era um pgrep a cada 2 s, sempre.
    readonly property string recordingFile: `${Paths.state}/record/recording.mp4`
    property bool fileSeen: false

    Timer {
        interval: 2000
        running: root.refCount === 0
        repeat: true

        onTriggered: {
            const seen = CUtils.fileExists(root.recordingFile);
            if (seen !== root.fileSeen) {
                root.fileSeen = seen;
                checkProc.running = true;
            }
        }
    }

    // Contagem do tempo gravado precisa do relógio em segundos (Time.refCount)
    readonly property bool countingTime: props.running && !props.paused
    onCountingTimeChanged: Time.refCount += countingTime ? 1 : -1
    Component.onCompleted: if (countingTime) Time.refCount++

    Connections {
        enabled: props.running && !props.paused
        function onSecondsChanged(): void {
            props.elapsed++;
        }

        target: Time // qmllint disable incompatible-type
    }
}
