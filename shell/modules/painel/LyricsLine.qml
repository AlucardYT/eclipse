import QtQuick
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// Letra sincronizada dentro do painel: uma frase por vez, em cima do dock
// (serviço Lyrics do Caelestia: LRCLIB com cache). Só existe com o painel aberto e "Letras" ligado.
Item {
    id: root

    readonly property var player: Players.active
    property int index: -1
    readonly property string line: index >= 0 ? (Lyrics.lyrics[index] ?? "").replace(/ /g, " ").trim() : ""
    property real maxWidth: 900

    function reloadTrack(): void {
        const p = Players.active;
        if (p?.trackTitle)
            Lyrics.setTrack(p.trackArtist, p.trackTitle, p.trackAlbum, p.length);
        else
            Lyrics.clearTrack();
    }

    implicitWidth: pill.width
    implicitHeight: pill.height
    Component.onCompleted: reloadTrack()

    // a posição do MPRIS não tem sinal: confere a linha só tocando
    Timer {
        running: !!root.player?.isPlaying && Lyrics.hasLyrics
        interval: 250
        repeat: true
        triggeredOnStart: true
        onTriggered: root.index = Lyrics.indexForTime(root.player?.position ?? 0)
    }

    Connections {
        target: Players

        function onActiveChanged(): void {
            root.reloadTrack();
        }
    }

    Connections {
        target: root.player
        ignoreUnknownSignals: true

        function onPostTrackChanged(): void {
            root.reloadTrack();
        }
    }

    Card {
        id: pill

        anchors.horizontalCenter: parent.horizontalCenter
        opacity: root.line !== "" ? 1 : 0
        scale: root.line !== "" ? 1 : 0.9
        width: Math.min(root.maxWidth, text.implicitWidth + Tokens.padding.extraLarge * 2)
        height: text.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.full

        Behavior on opacity {
            Anim {}
        }

        Behavior on scale {
            Anim {}
        }

        Behavior on width {
            Anim {}
        }

        StyledText {
            id: text

            anchors.centerIn: parent
            width: Math.min(implicitWidth, root.maxWidth - Tokens.padding.extraLarge * 2)
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            animate: true
            text: root.line
            font: Tokens.font.title.medium
        }
    }
}
