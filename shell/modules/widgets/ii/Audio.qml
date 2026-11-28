pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services as S
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Áudio do Eclipse com os atalhos de mudo que os widgets do ii chamam.
Singleton {
    readonly property var sink: S.Audio.sink
    readonly property var source: S.Audio.source
    readonly property var sinks: S.Audio.sinks
    readonly property var sources: S.Audio.sources

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    function toggleMicMute(): void {
        if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }
}
