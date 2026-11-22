import QtQuick
import QtQuick.Effects
import Eclipse.Config
import Eclipse.Services
import qs.services
import qs.utils

// Gato do player, batendo no ritmo das batidas do BeatTracker (aubio).
// - gif de 3 quadros (padrão: parado, pata esquerda, pata direita): a cada
//   batida desce uma pata (alternando) e volta a ficar com as duas no alto;
//   sem batida (intro, voz sozinha, pausado) fica parado.
// - gif de 2 quadros (uma pata em cada): cada batida troca a pata.
// - gif com mais quadros: roda com a velocidade proporcional ao BPM.
// A cor (colorizar) é aplicada em camada no próprio item, então o pulo da
// batida mexe gato e cor juntos (antes a cópia colorida ficava parada por
// cima do gif original e aparecia a borda branca dele a cada batida).
Item {
    id: root

    property bool colorizar: false
    property color cor: Colours.palette.m3primary

    readonly property bool tocando: visible && (Players.active?.isPlaying ?? false)
    readonly property int quadros: gif.frameCount
    readonly property bool porBatida: quadros === 2 || quadros === 3
    readonly property real bpm: Audio.beatTracker.bpm > 0 ? Audio.beatTracker.bpm : 120 // qmllint disable unresolved-type
    readonly property real intervalo: 60000 / Math.min(Math.max(bpm, 50), 220)
    property bool ladoEsquerdo: true

    function bater(): void {
        if (quadros === 3) {
            gif.currentFrame = ladoEsquerdo ? 1 : 2;
            ladoEsquerdo = !ladoEsquerdo;
            soltar.interval = Math.max(70, Math.min(140, intervalo * 0.4));
            soltar.restart();
        } else {
            gif.currentFrame = gif.currentFrame === 0 ? 1 : 0;
        }
        pulo.restart();
    }

    onTocandoChanged: {
        if (!tocando && quadros === 3) {
            soltar.stop();
            gif.currentFrame = 0;
        }
    }

    transformOrigin: Item.Bottom

    layer.enabled: colorizar
    layer.smooth: true
    layer.effect: MultiEffect {
        colorization: 1
        colorizationColor: root.cor
    }

    AnimatedImage {
        id: gif

        anchors.fill: parent
        source: Paths.absolutePath(Config.paths.mediaGif)
        asynchronous: true
        fillMode: AnimatedImage.PreserveAspectFit
        smooth: true
        mipmap: true
        // Quadros controlados à mão nunca tocam sozinhos (nem no instante em
        // que o gif ainda está carregando e frameCount é 0)
        playing: root.tocando && root.quadros > 3
        speed: root.bpm / Config.general.mediaGifSpeedAdjustment

        onStatusChanged: {
            if (status === AnimatedImage.Ready && root.porBatida)
                currentFrame = 0;
        }
    }

    ServiceRef {
        service: root.tocando ? Audio.beatTracker : null
    }

    Connections {
        target: Audio.beatTracker
        enabled: root.tocando && root.porBatida

        function onBeat(bpm: real): void {
            root.bater();
        }
    }

    // Volta às duas patas no alto depois da batida
    Timer {
        id: soltar

        onTriggered: gif.currentFrame = 0
    }

    SequentialAnimation {
        id: pulo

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
