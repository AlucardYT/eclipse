pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Clicker na gaveta de baixo: manda pelo eclipse-avisos (que conta e sincroniza) e lê
// o histórico do dados.json, igual à janela própria (~/Projetos/clicker/pc/qs).
Singleton {
    id: root

    readonly property string pastaDados: `${Quickshell.env("HOME")}/.local/share/eclipse/avisos`

    property var dias: ({})
    property var meusTextos: []
    property var padrao: []
    readonly property var textos: padrao.concat(meusTextos.filter(t => !t.r).map(t => t.m))

    property int seq: 0
    property int pendentes: 0
    property int combo: 0
    property double ultimoEnvio: 0
    property string estado: "parado" // parado | mandando | esperando | chegou | sem_resposta | erro
    property string titulo: ""
    property string detalhe: ""

    signal mandou(string msg)
    signal chegou
    signal falhou

    readonly property var hoje: {
        const o = dias[Qt.formatDate(new Date(), "yyyy-MM-dd")] || {};
        let e = 0, ch = 0;
        for (const ap in o) {
            e += o[ap][0];
            ch += o[ap][1];
        }
        return { total: e, chegaram: ch };
    }

    function enviar(msg: string): void {
        const agora = Date.now();
        combo = agora - ultimoEnvio < 5000 ? combo + 1 : 1;
        ultimoEnvio = agora;
        seq++;
        pendentes++;
        envio.createObject(root, { meu: seq, msg: msg || "" });
    }

    function evento(ev, meu: int): void {
        if (meu !== seq)
            return;
        estado = ev.e;
        if (ev.e === "mandando") {
            titulo = "Mandando…";
            detalhe = `“${ev.m}”`;
            mandou(ev.m);
        } else if (ev.e === "esperando") {
            titulo = "Esperando chegar…";
            detalhe = `“${ev.m}”`;
        } else {
            titulo = ev.t || "";
            detalhe = ev.d || "";
            if (ev.e === "chegou")
                chegou();
            else
                falhou();
        }
    }

    Component {
        id: envio

        Process {
            id: p

            property int meu
            property string msg

            running: true
            command: msg ? ["eclipse-avisos", "enviar", "--json", "--msg", msg] : ["eclipse-avisos", "enviar", "--json"]
            stdout: SplitParser {
                onRead: data => {
                    try {
                        root.evento(JSON.parse(data), p.meu);
                    } catch (e) {}
                }
            }
            onExited: {
                root.pendentes--;
                p.destroy();
            }
        }
    }

    FileView {
        path: `${root.pastaDados}/dados.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.dias = d.dias || {};
                root.meusTextos = ((d.textos || {}).lista || []).filter(t => t && t.m && !t.x).sort((a, b) => (a.q || 0) - (b.q || 0));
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

    // a janela grande (histórico, meus textos)
    function abrirJanela(): void {
        Quickshell.execDetached(["eclipse-avisos", "janela"]);
    }
}
