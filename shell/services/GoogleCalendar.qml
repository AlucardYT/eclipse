pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Eventos das agendas do Google (endereço secreto iCal), no lugar do PastafarianCalendar.
// Agendas em ~/.config/caelestia/google-calendar.json; o script fica em ~/.config/caelestia/gcal/
Singleton {
    id: root

    property var events: []
    property bool loaded: false

    readonly property string home: Quickshell.env("HOME")

    function reload(): void {
        proc.running = false;
        proc.running = true;
    }

    Process {
        id: proc

        command: [`${root.home}/.local/state/caelestia/gcal-venv/bin/python`, `${root.home}/.config/caelestia/gcal/gcal-events.py`]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim())
                    return; // execução interrompida por um reload
                try {
                    const data = JSON.parse(text);
                    if (Array.isArray(data)) {
                        root.events = data;
                        root.loaded = true;
                    }
                } catch (e) {
                    console.warn("GoogleCalendar: saída inválida do script:", e);
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim()) console.warn(text.trim())
        }
    }

    // Recarrega quando muda a lista de agendas
    FileView {
        path: `${root.home}/.config/caelestia/google-calendar.json`
        watchChanges: true
        onFileChanged: root.reload()
    }

    Connections {
        target: Nmcli
        function onIsConnectedChanged() {
            if (Nmcli.isConnected)
                root.reload();
        }
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        onTriggered: root.reload()
    }
}
