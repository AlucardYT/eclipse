pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Ponte com o Vice (clipes estilo Medal: https://github.com/splitshotz/Vice), que já guarda o
// replay em memória. Fala pelo socket dele (/tmp/vice/vice.sock: "status", "clip") e liga/desliga
// pelo serviço de usuário vice.service. Só consulta quando alguém pede (sem polling).
Singleton {
    id: root

    property bool running: false
    property bool ready: false
    property string backend: ""
    property int clips: 0
    property string output: `${Quickshell.env("HOME")}/Videos/Vice`
    property string clipKey: ""
    property bool busy: false

    // depois de cada consulta de status (com ou sem resposta)
    signal statusUpdated

    function refresh(): void {
        sock.pending = "status";
        sock.connected = false;
        sock.connected = true;
    }

    function clip(): void {
        sock.pending = "clip";
        sock.connected = false;
        sock.connected = true;
        later.restart();
    }

    function start(): void {
        busy = true;
        Quickshell.execDetached(["systemctl", "--user", "start", "vice.service"]);
        later.restart();
    }

    function stop(): void {
        busy = true;
        // vice stop vale também para um Vice aberto fora do systemd
        Quickshell.execDetached(["sh", "-c", "systemctl --user stop vice.service; vice stop >/dev/null 2>&1; true"]);
        later.restart();
    }

    function openUi(): void {
        Quickshell.execDetached(["vice", "ui"]);
    }

    Socket {
        id: sock

        property string pending: ""

        path: "/tmp/vice/vice.sock"
        onConnectedChanged: {
            if (connected && pending) {
                write(pending + "\n");
                flush();
            }
        }
        onError: {
            const wasStatus = pending === "status";
            if (wasStatus) {
                root.running = false;
                root.ready = false;
            }
            pending = "";
            root.busy = false;
            if (wasStatus)
                root.statusUpdated();
        }

        parser: SplitParser {
            onRead: line => {
                if (sock.pending === "status") {
                    try {
                        const d = JSON.parse(line);
                        root.running = !!d.running;
                        root.ready = !!d.ready;
                        root.backend = d.backend ?? "";
                        root.clips = d.clips ?? 0;
                        root.output = d.output || root.output;
                        root.clipKey = (d.clip_key ?? "").replace(/^KEY_/, "");
                    } catch (e) {}
                    root.busy = false;
                    sock.pending = "";
                    sock.connected = false;
                    root.statusUpdated();
                    return;
                }
                sock.pending = "";
                sock.connected = false;
            }
        }
    }

    // o Vice leva uns segundos para subir/salvar: consulta de novo depois
    Timer {
        id: later

        interval: 2500
        onTriggered: root.refresh()
    }
}
