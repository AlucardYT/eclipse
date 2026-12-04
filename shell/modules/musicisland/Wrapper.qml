pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.modules.gamepanel
import qs.modules.alerts as AvisosMod

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    property bool showing: false
    property bool armed: false
    property var track: ({ title: "", artist: "", art: "", icon: "" })
    readonly property bool shouldBeActive: Features.on("musicisland") && showing && Hypr.focusedMonitor?.name === screen.name && !screenState.dashboard
    property real offsetScale: shouldBeActive ? 0 : 1

    property int combo: 0
    property string alertTitle

    visible: offsetScale < 1
    anchors.topMargin: (-implicitHeight - 5) * offsetScale
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    function pop(): void {
        const p = Players.active;
        if (!armed || !GamePanelConfig.button("musicaTopo") || !p?.trackTitle)
            return;
        track = { title: p.trackTitle, artist: p.trackArtist ?? "", art: Players.getArtUrl(p), icon: "" };
        hideTimer.interval = 4500;
        showing = true;
        hideTimer.restart();
    }

    function aviso(titulo: string, texto: string, icone: string): void {
        combo = showing && track.aviso && alertTitle === titulo ? combo + 1 : 1;
        alertTitle = titulo;
        track = { title: combo > 1 ? `${titulo} x${combo}` : titulo, artist: texto, art: "", icon: icone || "notifications", aviso: true };
        hideTimer.interval = 5000;
        showing = true;
        hideTimer.restart();
    }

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
        target: Features.on("alerts") ? AvisosMod.Alerts : null
        ignoreUnknownSignals: true

        function onReceived(titulo: string, texto: string, icone: string): void {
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
