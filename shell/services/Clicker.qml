pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string dataDir: `${Quickshell.env("HOME")}/.local/share/eclipse/avisos`

    property var dayCount: ({})
    property var myTexts: []
    property var padrao: []
    readonly property var textos: padrao.concat(myTexts.filter(t => !t.r).map(t => t.m))

    property int seq: 0
    property int pending: 0
    property int combo: 0
    property double lastSend: 0
    property string estado: "parado"
    property string titulo: ""
    property string detail: ""

    readonly property var todayDate: {
        const o = dayCount[Qt.formatDate(new Date(), "yyyy-MM-dd")] || {};
        let e = 0, ch = 0;
        for (const ap in o) {
            e += o[ap][0];
            ch += o[ap][1];
        }
        return { total: e, chegaram: ch };
    }

    signal sent(string msg)
    signal chegou
    signal falhou

    function enviar(msg: string): void {
        const agora = Date.now();
        combo = agora - lastSend < 5000 ? combo + 1 : 1;
        lastSend = agora;
        seq++;
        pending++;
        sending.createObject(root, { mine: seq, msg: msg || "" });
    }

    function event(ev, mine: int): void {
        if (mine !== seq)
            return;
        estado = ev.e;
        if (ev.e === "mandando") {
            titulo = "Mandando…";
            detail = `“${ev.m}”`;
            sent(ev.m);
        } else if (ev.e === "esperando") {
            titulo = "Esperando chegar…";
            detail = `“${ev.m}”`;
        } else {
            titulo = ev.t || "";
            detail = ev.d || "";
            if (ev.e === "chegou")
                chegou();
            else
                falhou();
        }
    }

    function openWindow(): void {
        Quickshell.execDetached(["eclipse-avisos", "janela"]);
    }

    Component {
        id: sending

        Process {
            id: p

            property int mine
            property string msg

            running: true
            command: msg ? ["eclipse-avisos", "enviar", "--json", "--msg", msg] : ["eclipse-avisos", "enviar", "--json"]
            stdout: SplitParser {
                onRead: data => {
                    try {
                        root.event(JSON.parse(data), p.mine);
                    } catch (e) {}
                }
            }
            onExited: {
                root.pending--;
                p.destroy();
            }
        }
    }

    FileView {
        path: `${root.dataDir}/dados.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.dayCount = d.dayCount || {};
                root.myTexts = ((d.textos || {}).lista || []).filter(t => t && t.m && !t.x).sort((a, b) => (a.q || 0) - (b.q || 0));
            } catch (e) {}
        }
    }

    Process {
        running: true
        command: ["eclipse-avisos", "textos", "padrao"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.padrao = JSON.parse(text);
                } catch (e) {}
            }
        }
    }
}
