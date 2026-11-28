pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Mídia tocando (services/Players.qml do Eclipse) com a API do ii.
Singleton {
    id: root

    readonly property var players: Players.list
    readonly property MprisPlayer activePlayer: Players.active
    readonly property var activeTrack: activePlayer ? ({ title: activePlayer.trackTitle, artist: activePlayer.trackArtist, album: activePlayer.trackAlbum }) : null
    readonly property bool isPlaying: activePlayer?.isPlaying ?? false
    readonly property string artUrl: activePlayer ? Players.getArtUrl(activePlayer) : ""

    function hasTrackLength(p: var): bool {
        return !!p && Players.lengthOf(p) > 0;
    }
    function trackLengthOf(p: var): real {
        return p ? Players.lengthOf(p) : 0;
    }
    function trackPositionOf(p: var): real {
        return p?.position ?? 0;
    }
    function trackProgressOf(p: var): real {
        const l = trackLengthOf(p);
        return l > 0 ? Math.max(0, Math.min(1, trackPositionOf(p) / l)) : 0;
    }
    function seekFraction(p: var, f: real): void {
        if (p && p.canSeek)
            p.position = f * trackLengthOf(p);
    }
    function next(): void {
        activePlayer?.next();
    }
    function previous(): void {
        activePlayer?.previous();
    }
    function togglePlaying(): void {
        activePlayer?.togglePlaying();
    }
}
