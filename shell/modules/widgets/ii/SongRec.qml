pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property bool running: proc.running

    function toggleRunning(): void {
        if (proc.running) {
            proc.found = true;
            proc.running = false;
            return;
        }
        const saida = Audio.sink?.name ?? "";
        proc.command = ["timeout", "30", "songrec", "recognize", "-j", "-i", "5"].concat(saida ? ["-d", saida + ".monitor"] : []);
        proc.found = false;
        proc.running = true;
        Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_note", "-t", "3000", "Ouvindo…", "Tentando reconhecer a música que está tocando"]);
    }

    Process {
        id: proc

        property bool found: false

        stdout: SplitParser {
            onRead: linha => {
                let j;
                try {
                    j = JSON.parse(linha);
                } catch (e) {
                    return;
                }
                const t = j?.track;
                if (!t)
                    return;
                proc.found = true;
                Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_note", t.title ?? "Música", t.subtitle ?? ""]);
                proc.running = false;
            }
        }
        onExited: if (!found)
            Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_off", "-t", "4000", "Não reconheci a música", "Tente com o som um pouco mais alto"])
    }
}
