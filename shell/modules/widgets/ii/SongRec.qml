pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// "Que música é essa?" dos widgets de busca: songrec ouvindo o som do PC (monitor da saída
// padrão) até reconhecer ou 30 s; o resultado vai numa notificação. Clicar de novo cancela.
Singleton {
    id: root

    readonly property bool running: proc.running

    function toggleRunning(): void {
        if (proc.running) {
            proc.achou = true; // cancelado: sem aviso de "não reconheci"
            proc.running = false;
            return;
        }
        const saida = Audio.sink?.name ?? "";
        proc.command = ["timeout", "30", "songrec", "recognize", "-j", "-i", "5"].concat(saida ? ["-d", saida + ".monitor"] : []);
        proc.achou = false;
        proc.running = true;
        Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_note", "-t", "3000", "Ouvindo…", "Tentando reconhecer a música que está tocando"]);
    }

    Process {
        id: proc

        property bool achou: false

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
                proc.achou = true;
                Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_note", t.title ?? "Música", t.subtitle ?? ""]);
                proc.running = false;
            }
        }
        onExited: if (!achou)
            Quickshell.execDetached(["notify-send", "-a", "Shell", "-i", "music_off", "-t", "4000", "Não reconheci a música", "Tente com o som um pouco mais alto"])
    }
}
