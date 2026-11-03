pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.painel
import qs.modules.avisos as AvisosMod

// Ilha da música: desce da borda de cima (como as outras gavetas do Eclipse) quando a faixa
// troca, mostra "música · cantor" e sobe sozinha depois de alguns segundos, como um aviso push.
// Ligada pelo "Aviso da música" do mini player do painel de jogo.
// Os avisos remotos (eclipse-avisos) também usam a ilha: "título · texto" com um ícone.
Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    property bool showing: false
    // não aparece logo que o shell inicia (a faixa atual "troca" ao carregar)
    property bool armed: false
    property var track: ({ title: "", artist: "", art: "", icon: "" })
    readonly property bool shouldBeActive: showing && Hypr.focusedMonitor?.name === screen.name && !screenState.dashboard
    property real offsetScale: shouldBeActive ? 0 : 1

    function pop(): void {
        const p = Players.active;
        if (!armed || !PainelConfig.button("musicaTopo") || !p?.trackTitle)
            return;
        track = { title: p.trackTitle, artist: p.trackArtist ?? "", art: Players.getArtUrl(p), icon: "" };
        hideTimer.interval = 4500;
        showing = true;
        hideTimer.restart();
    }

    // combo: aviso igual chegando com a ilha ainda na tela soma (x2, x3…)
    property int combo: 0
    property string avisoTitulo

    function aviso(titulo: string, texto: string, icone: string): void {
        combo = showing && track.aviso && avisoTitulo === titulo ? combo + 1 : 1;
        avisoTitulo = titulo;
        track = { title: combo > 1 ? `${titulo} x${combo}` : titulo, artist: texto, art: "", icon: icone || "notifications", aviso: true };
        hideTimer.interval = 5000;
        showing = true;
        hideTimer.restart();
    }

    visible: offsetScale < 1
    anchors.topMargin: (-implicitHeight - 5) * offsetScale
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Timer {
        running: true
        interval: 4000
        onTriggered: root.armed = true
    }

    Timer {
        id: hideTimer

        interval: 4500
        onTriggered: root.showing = false
    }

    Connections {
        target: Plugins.ativo("avisos") ? AvisosMod.Avisos : null
        ignoreUnknownSignals: true

        function onRecebido(titulo: string, texto: string, icone: string): void {
            root.aviso(titulo, texto, icone);
        }
    }

    Connections {
        target: Players

        function onActiveChanged(): void {
            root.pop();
        }
    }

    Connections {
        target: Players.active
        ignoreUnknownSignals: true

        function onPostTrackChanged(): void {
            root.pop();
        }
    }

    Loader {
        id: content

        anchors.left: parent.left
        anchors.top: parent.top
        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            track: root.track
        }
    }
}
