import QtQuick
import Quickshell
import Quickshell.Io

Socket {
    id: root

    property bool metrics: false
    property int interval: GamePanelConfig.metricsInterval

    signal metricsReceived(var m)
    signal killed(int pid, string how)
    signal failed(string msg)

    function send(obj: var): void {
        if (!connected)
            return;
        write(JSON.stringify(obj) + "\n");
        flush();
    }

    function syncMetrics(): void {
        send({ cmd: "metrics", on: metrics, interval: interval });
    }

    path: `${Quickshell.env("XDG_RUNTIME_DIR")}/painel/daemon.sock`
    connected: true

    onConnectedChanged: {
        if (connected && metrics)
            syncMetrics();
    }
    onMetricsChanged: syncMetrics()
    onIntervalChanged: syncMetrics()

    parser: SplitParser {
        onRead: line => {
            let m;
            try {
                m = JSON.parse(line);
            } catch (e) {
                return;
            }
            if (m.ev === "metrics")
                root.metricsReceived(m);
            else if (m.ev === "guide")
                GamePanel.guide();
            else if (m.ev === "killed")
                root.killed(m.pid, m.how);
            else if (m.ev === "error")
                root.failed(m.msg);
        }
    }

    readonly property Timer retry: Timer {
        interval: 3000
        repeat: true
        running: !root.connected
        onTriggered: {
            root.connected = false;
            root.connected = true;
        }
    }
}
