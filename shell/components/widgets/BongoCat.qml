import QtQuick
import QtQuick.Effects
import Eclipse.Config
import Eclipse.Services
import qs.services
import qs.utils

Item {
    id: root

    property bool colorizar: false
    property color cor: Colours.palette.m3primary

    readonly property bool tocando: visible && (Players.active?.isPlaying ?? false)
    readonly property int frames: gif.frameCount
    readonly property bool perBeat: frames === 2 || frames === 3
    readonly property real bpm: Audio.beatTracker.bpm > 0 ? Audio.beatTracker.bpm : 120 // qmllint disable unresolved-type
    readonly property real period: 60000 / Math.min(Math.max(bpm, 50), 220)
    property bool leftSide: true

    transformOrigin: Item.Bottom

    layer.enabled: colorizar
    layer.smooth: true
    layer.effect: MultiEffect {
        colorization: 1
        colorizationColor: root.cor
    }

    onTocandoChanged: {
        if (!tocando && frames === 3) {
            drop.stop();
            gif.currentFrame = 0;
        }
    }

    function hit(): void {
        if (frames === 3) {
            gif.currentFrame = leftSide ? 1 : 2;
            leftSide = !leftSide;
            drop.interval = Math.max(70, Math.min(140, period * 0.4));
            drop.restart();
        } else {
            gif.currentFrame = gif.currentFrame === 0 ? 1 : 0;
        }
        hop.restart();
    }

    AnimatedImage {
        id: gif

        anchors.fill: parent
        source: Paths.absolutePath(Config.paths.mediaGif)
        asynchronous: true
        fillMode: AnimatedImage.PreserveAspectFit
        smooth: true
        mipmap: true
        playing: root.tocando && root.frames > 3
        speed: root.bpm / Config.general.mediaGifSpeedAdjustment

        onStatusChanged: {
            if (status === AnimatedImage.Ready && root.perBeat)
                currentFrame = 0;
        }
    }

    ServiceRef {
        service: root.tocando ? Audio.beatTracker : null
    }

    Connections {
        target: Audio.beatTracker
        enabled: root.tocando && root.perBeat

        function onBeat(bpm: real): void {
            root.hit();
        }
    }

    Timer {
        id: drop

        onTriggered: gif.currentFrame = 0
    }

    SequentialAnimation {
        id: hop

        NumberAnimation {
            target: root
            property: "scale"
            to: 0.96
            duration: 40
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root
            property: "scale"
            to: 1
            duration: 160
            easing.type: Easing.OutBack
        }
    }
}
