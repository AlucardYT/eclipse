import QtQuick
import Eclipse.Config
import Eclipse.Services
import qs.services
import qs.utils

// Gato do player: com o gif de 2 quadros (uma pata em cada), cada batida
// detectada pelo BeatTracker (aubio) troca a pata — bate junto com o bumbo.
// Gif com mais quadros: roda com a velocidade proporcional ao BPM (antigo).
AnimatedImage {
    id: root

    readonly property bool tocando: visible && (Players.active?.isPlaying ?? false)
    readonly property bool duasPatas: frameCount === 2
    readonly property real bpm: Audio.beatTracker.bpm > 0 ? Audio.beatTracker.bpm : 120 // qmllint disable unresolved-type
    property double ultimaBatida: 0

    function bater(): void {
        currentFrame = currentFrame === 0 ? 1 : 0;
        ultimaBatida = Date.now();
        pulo.restart();
    }

    source: Paths.absolutePath(Config.paths.mediaGif)
    asynchronous: true
    fillMode: AnimatedImage.PreserveAspectFit
    playing: tocando && !duasPatas
    speed: bpm / Config.general.mediaGifSpeedAdjustment
    transformOrigin: Item.Bottom

    ServiceRef {
        service: root.tocando ? Audio.beatTracker : null
    }

    Connections {
        target: Audio.beatTracker
        enabled: root.tocando && root.duasPatas

        function onBeat(bpm: real): void {
            root.bater();
        }
    }

    // Trecho sem batida clara (intro, voz sozinha): segue no BPM estimado
    Timer {
        running: root.tocando && root.duasPatas
        repeat: true
        interval: 60000 / root.bpm
        onTriggered: {
            if (Date.now() - root.ultimaBatida > interval * 1.6)
                root.bater();
        }
    }

    SequentialAnimation {
        id: pulo

        NumberAnimation {
            target: root
            property: "scale"
            to: 1.04
            duration: 50
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root
            property: "scale"
            to: 1
            duration: 140
            easing.type: Easing.OutCubic
        }
    }
}
