pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.painel

// Ilha da música: desce da borda de cima (como as outras gavetas do Caelestia) quando a faixa
// troca, mostra "música · cantor" e sobe sozinha depois de alguns segundos, como um aviso push.
// Ligada pelo "Aviso da música" do mini player do painel de jogo.
Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    property bool showing: false
    // não aparece logo que o shell inicia (a faixa atual "troca" ao carregar)
    property bool armed: false
    property var track: ({ title: "", artist: "", art: "" })
    readonly property bool shouldBeActive: showing && Hypr.focusedMonitor?.name === screen.name && !screenState.dashboard
    property real offsetScale: shouldBeActive ? 0 : 1

    function pop(): void {
        const p = Players.active;
        if (!armed || !PainelConfig.button("musicaTopo") || !p?.trackTitle)
            return;
        track = { title: p.trackTitle, artist: p.trackArtist ?? "", art: Players.getArtUrl(p) };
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
