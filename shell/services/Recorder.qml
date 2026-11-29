pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import qs.services
import qs.utils

Singleton {
    id: root

    readonly property alias running: props.running
    readonly property alias paused: props.paused
    readonly property alias elapsed: props.elapsed
    readonly property alias finishedPath: props.finishedPath
    property int refCount: 0
    property bool needsStart
    property list<string> startArgs
    property string startAudio
    property bool needsStop
    property bool needsPause

    readonly property string recordingFile: `${Paths.state}/record/recording.mp4`
    property bool fileSeen: false

    readonly property bool countingTime: props.running && !props.paused

    onCountingTimeChanged: Time.refCount += countingTime ? 1 : -1
    Component.onCompleted: if (countingTime) Time.refCount++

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
        property real elapsed: 0
        property string finishedPath: ""

        reloadableId: "recorder"
    }

    Process {
        id: checkProc

        running: true
        command: ["pgrep", "-f", "^gpu-screen-recorder .*eclipse/record/recording"]
        onExited: code => { // qmllint disable signal-handler-parameters
            const running = code === 0;

            if (running && root.needsStop) {
                Quickshell.execDetached(["eclipse", "record"]);
                props.running = false;
                props.paused = false;
                findFinished.restart();
                Audio.playVideoStop();
            } else if (running && root.needsPause) {
                Quickshell.execDetached(["eclipse", "record", "-p"]);
                props.paused = !props.paused;
            } else if (!running && root.needsStart) {
                Quickshell.execDetached({
                    command: ["eclipse", "record", ...root.startArgs],
                    environment: {
                        ECLIPSE_RECORD_AUDIO: root.startAudio
                    }
                });
                props.running = true;
                props.paused = false;
                props.elapsed = 0;
                props.finishedPath = "";
                Audio.playVideoRecord();
            } else if (running !== props.running) {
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

    Process {
        id: existsProc

        command: ["test", "-e", props.finishedPath]
        onExited: code => { // qmllint disable signal-handler-parameters
            if (code !== 0)
                props.finishedPath = "";
        }
    }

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

    Connections {
        enabled: props.running && !props.paused
        target: Time // qmllint disable incompatible-type

        function onSecondsChanged(): void {
            props.elapsed++;
        }
    }
}
