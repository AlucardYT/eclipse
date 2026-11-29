import QtQuick
import QtMultimedia

Item {
    id: root

    property url videoSource
    property bool autoStart: true
    property bool audioMuted: true
    property real audioVolume: 1
    property real playbackRate: 1

    property alias playbackState: root._activePlaybackState
    property alias mediaStatus: root._activeMediaStatus
    property alias error: root._activeError
    property alias errorString: root._activeErrorString

    readonly property bool playing: playbackState === MediaPlayer.PlayingState

    property bool _usePlayerA: true
    property int _activePlaybackState: _usePlayerA ? playerA.playbackState : playerB.playbackState
    property int _activeMediaStatus: _usePlayerA ? playerA.mediaStatus : playerB.mediaStatus
    property int _activeError: _usePlayerA ? playerA.error : playerB.error
    property string _activeErrorString: _usePlayerA ? playerA.errorString : playerB.errorString

    property bool hasFrame: false

    property bool _swapping: false
    property bool _awaitingFrame: false
    property bool forceFrameRenderA: false
    property bool forceFrameRenderB: false

    function play() {
        const active = _swapping ? (_pendingSwapToA ? playerA : playerB) : (_usePlayerA ? playerA : playerB);
        if (videoSource != "" && videoSource.toString() !== "")
            active.play();
    }

    function pause() {
        const active = _swapping ? (_pendingSwapToA ? playerA : playerB) : (_usePlayerA ? playerA : playerB);
        active.pause();
    }

    function stop() {
    }

    anchors.fill: parent

    AudioOutput {
        id: audioA
        volume: root.audioVolume
    }

    AudioOutput {
        id: audioB
        volume: root.audioVolume
    }

    VideoOutput {
        id: outputA
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: root._usePlayerA
    }

    Connections {
        target: outputA.videoSink
        function onVideoFrameChanged(): void {
            root._frameArrived(true);
        }
    }

    MediaPlayer {
        id: playerA

        playbackRate: root.playbackRate
        videoOutput: outputA
        audioOutput: root.audioMuted ? null : audioA
        loops: MediaPlayer.Infinite
        autoPlay: false

        onErrorOccurred: (error, errorString) => {
            if (error !== MediaPlayer.NoError)
                console.warn("VideoPlayer A: error:", errorString);
        }

        onPositionChanged: {
            if (root.forceFrameRenderA && playerA.position > 0) {
                root.forceFrameRenderA = false;
                playerA.pause();
            }
        }

        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.InvalidMedia)
                console.warn("VideoPlayer A: invalid media:", playerA.source, playerA.errorString);

            if (!root._usePlayerA && !root._swapping && mediaStatus === MediaPlayer.LoadedMedia) {
                root._performSwap(true);
            }

            if (root._usePlayerA && mediaStatus === MediaPlayer.LoadedMedia && playerB.source == "" && !root._swapping) {
                if (root.autoStart) {
                    playerA.play();
                } else {
                    root.forceFrameRenderA = true;
                    playerA.play();
                }
            }
        }
    }

    VideoOutput {
        id: outputB
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: !root._usePlayerA
    }

    Connections {
        target: outputB.videoSink
        function onVideoFrameChanged(): void {
            root._frameArrived(false);
        }
    }

    MediaPlayer {
        id: playerB

        playbackRate: root.playbackRate
        videoOutput: outputB
        audioOutput: root.audioMuted ? null : audioB
        loops: MediaPlayer.Infinite
        autoPlay: false

        onErrorOccurred: (error, errorString) => {
            if (error !== MediaPlayer.NoError)
                console.warn("VideoPlayer B: error:", errorString);
        }

        onPositionChanged: {
            if (root.forceFrameRenderB && playerB.position > 0) {
                root.forceFrameRenderB = false;
                playerB.pause();
            }
        }

        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.InvalidMedia)
                console.warn("VideoPlayer B: invalid media:", playerB.source, playerB.errorString);

            if (root._usePlayerA && !root._swapping && mediaStatus === MediaPlayer.LoadedMedia) {
                root._performSwap(false);
            }
        }
    }

    property bool _pendingSwapToA: true

    Timer {
        id: deferredPlayTimer
        interval: 100
        repeat: false
        onTriggered: root._executeDeferredSwap()
    }

    Timer {
        id: frameFallbackTimer
        interval: 2000
        repeat: false
        onTriggered: if (root._awaitingFrame) root._finishSwap()
    }

    function _frameArrived(fromA: bool): void {
        const player = fromA ? playerA : playerB;
        if (player.source == "")
            return;
        if (_awaitingFrame) {
            if (fromA === _pendingSwapToA)
                _finishSwap();
            return;
        }
        if (fromA === _usePlayerA && !hasFrame)
            hasFrame = true;
    }

    function _performSwap(swapToA) {
        _swapping = true;
        _pendingSwapToA = swapToA;

        deferredPlayTimer.restart();
    }

    function _finishSwap(): void {
        frameFallbackTimer.stop();
        _awaitingFrame = false;
        const swapToA = _pendingSwapToA;
        const oldPlayer = swapToA ? playerB : playerA;
        root._usePlayerA = swapToA;
        hasFrame = true;
        Qt.callLater(() => {
            oldPlayer.source = "";
            root._swapping = false;
        });
    }

    function _executeDeferredSwap() {
        const swapToA = _pendingSwapToA;
        const newPlayer = swapToA ? playerA : playerB;

        root._awaitingFrame = true;
        frameFallbackTimer.restart();

        if (root.autoStart) {
            newPlayer.play();
        } else {
            if (swapToA)
                root.forceFrameRenderA = true;
            else
                root.forceFrameRenderB = true;
            newPlayer.play();
        }
    }

    onVideoSourceChanged: {
        if (videoSource == "" || videoSource.toString() === "") {
            playerA.source = "";
            playerB.source = "";
            return;
        }

        if (playerA.source == "" && playerB.source == "") {
            playerA.source = videoSource;
            _usePlayerA = true;
            return;
        }

        const inactivePlayer = _usePlayerA ? playerB : playerA;
        inactivePlayer.source = videoSource;
    }

    Component.onCompleted: {
        if (videoSource != "" && videoSource.toString() !== "") {
            playerA.source = videoSource;
            _usePlayerA = true;
        }
    }
}
