pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Services
import qs.services

// Cena do Wallpaper Engine convertida em QML (eclipse-we-nativo → ~/.cache/eclipse/wenativo/<id>/).
// Roda dentro do shell, sem o linux-wallpaperengine: imagens, efeitos (shaders traduzidos),
// partículas na GPU, textos/scripts e sons.
Item {
    id: root

    // pasta da cena convertida
    property string pasta: ""
    property bool pausado: false
    property bool ativo: true
    // muda quando a cena é reconvertida: URL nova evita o cache de componentes do QML
    property int versao: 0
    readonly property bool pronta: loader.status === Loader.Ready && loader.item !== null
    readonly property bool falhou: loader.status === Loader.Error
    readonly property var cena: loader.item

    clip: true

    Loader {
        id: loader

        asynchronous: true
        active: root.pasta !== "" && root.ativo
        source: root.pasta !== "" ? "file://" + root.pasta + "/cena.qml?v=" + root.versao : ""

        // "cover": preenche a tela cortando o que sobra, como o WE
        readonly property real escala: item ? Math.max(root.width / item.width, root.height / item.height) : 1
        x: item ? (root.width - item.width * escala) / 2 : 0
        y: item ? (root.height - item.height * escala) / 2 : 0
        transformOrigin: Item.TopLeft
        scale: escala

        onStatusChanged: if (status === Loader.Error) console.warn("CenaNativa: falha ao carregar", source)
    }

    // relógio da cena: só anda quando visível e não pausado
    property real tempo: 0
    FrameAnimation {
        id: relogio
        running: root.pronta && !!root.cena && root.visible && !root.pausado && root.cena.usaTempo
        onTriggered: {
            const dt = Math.min(frameTime, 0.1);
            root.tempo += dt;
            root.cena.tempo = root.tempo;
            root.cena.dt = dt;
            if (root.cena.usaScripts)
                root.cena.tickScripts();
        }
    }
    // cenas só com scripts de relógio/texto: 4x por segundo basta
    Timer {
        running: root.pronta && !!root.cena && root.visible && !root.pausado && !root.cena.usaTempo && root.cena.usaScripts
        interval: 250
        repeat: true
        onTriggered: {
            root.tempo += 0.25;
            root.cena.tempo = root.tempo;
            root.cena.dt = 0.25;
            root.cena.tickScripts();
        }
    }

    Binding {
        when: root.pronta
        target: root.cena
        property: "rodando"
        value: !root.pausado && root.visible
    }
    // texturas intermediárias no tamanho da tela, não da cena (cena 4K numa tela 1080p)
    Binding {
        when: root.pronta && !!root.cena
        target: root.cena
        property: "resolucao"
        value: Math.min(1, loader.escala * (root.Window.window ? root.Window.window.devicePixelRatio : 1))
    }
    Binding {
        when: root.pronta
        target: root.cena
        property: "volume"
        value: Wallpapers.weGain
    }
    Binding {
        when: root.pronta
        target: root.cena
        property: "mudo"
        value: Wallpapers.weSilent || root.pausado
    }

    // espectro de áudio só para cenas que usam (barras, pulsar com a música)
    readonly property bool querAudio: root.pronta && !!root.cena && !!root.cena.usaAudio && !root.pausado
    ServiceRef {
        service: root.querAudio ? Audio.cava : null
    }
    Binding {
        when: root.querAudio
        target: root.cena
        property: "espectro"
        value: ({ left: Audio.cava.values, right: Audio.cava.values })
    }
}
