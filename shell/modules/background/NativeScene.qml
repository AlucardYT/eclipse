pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Services
import qs.services

Item {
    id: root

    property string pasta: ""
    property bool pausado: false
    property bool ativo: true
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

        readonly property real escala: item ? Math.max(root.width / item.width, root.height / item.height) : 1
        x: item ? (root.width - item.width * escala) / 2 : 0
        y: item ? (root.height - item.height * escala) / 2 : 0
        transformOrigin: Item.TopLeft
        scale: escala

        onStatusChanged: if (status === Loader.Error) console.warn("NativeScene: falha ao carregar", source)
    }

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
