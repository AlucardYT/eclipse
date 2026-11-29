pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.i18n

Singleton {
    id: root

    property var events: []
    property bool loaded: false

    readonly property string home: Quickshell.env("HOME")

    readonly property var _lemb: config.lembretes ?? ({})
    readonly property bool lembretesAtivos: _lemb.ativo ?? true
    readonly property int minutosAntes: _lemb.minutosAntes ?? 10
    readonly property bool avisarNoInicio: _lemb.noInicio ?? true
    readonly property bool resumoDoDia: _lemb.resumoDoDia ?? true
    readonly property string horaResumo: _lemb.horaResumo ?? "09:00"

    function definirLembrete(chave: string, valor: var): void {
        const l = Object.assign({}, config.lembretes ?? {});
        l[chave] = valor;
        config.lembretes = l;
    }

    function reload(): void {
        proc.running = false;
        proc.running = true;
    }

    function _avisar(titulo: string, corpo: string): void {
        Quickshell.execDetached(["notify-send", "-a", Tr.tr("Events"), "-i", "x-office-calendar", titulo, corpo]);
    }

    function _hhmm(d: date): string {
        return Qt.formatTime(d, "HH:mm");
    }

    function verificar(): void {
        if (!loaded || !lembretesAtivos)
            return;

        const agora = new Date();
        const hoje = Qt.formatDate(agora, "yyyy-MM-dd");
        const feitos = Object.assign({}, avisados.feitos ?? {});
        let mudou = false;

        const marcar = chave => {
            feitos[chave] = Date.now();
            mudou = true;
        };

        const amanha = Qt.formatDate(new Date(agora.getTime() + 86400000), "yyyy-MM-dd");
        for (const dia of events) {
            if (dia.day !== hoje && dia.day !== amanha)
                continue;
            for (const ev of dia.events ?? []) {
                const inicio = new Date(ev.start);
                if (isNaN(inicio.getTime()))
                    continue;
                const ms = inicio.getTime() - agora.getTime();
                const base = `${ev.start}|${ev.title}`;

                if (minutosAntes > 0 && ms > 0 && ms <= minutosAntes * 60000 && !feitos[base + "|antes"]) {
                    const min = Math.max(1, Math.round(ms / 60000));
                    _avisar(ev.title, Tr.tr("Starts at %1 (in %2 min)").arg(_hhmm(inicio)).arg(min));
                    marcar(base + "|antes");
                }
                if (avisarNoInicio && ms <= 0 && ms > -5 * 60000 && !feitos[base + "|inicio"]) {
                    _avisar(ev.title, Tr.tr("Starting now (%1)").arg(_hhmm(inicio)));
                    marcar(base + "|inicio");
                }
            }
        }

        if (resumoDoDia && !feitos[`resumo|${hoje}`]) {
            const [h, m] = horaResumo.split(":").map(n => parseInt(n) || 0);
            const alvo = new Date(agora);
            alvo.setHours(h, m, 0, 0);
            const atraso = agora.getTime() - alvo.getTime();
            if (atraso >= 0) {
                const dia = events.find(d => d.day === hoje);
                const linhas = [...(dia?.allDay ?? []), ...(dia?.events ?? []).map(e => `${_hhmm(new Date(e.start))} ${e.title}`)];
                if (linhas.length)
                    _avisar(linhas.length === 1 ? Tr.tr("Today's events") : Tr.tr("Today's events (%1)").arg(linhas.length), linhas.join("\n"));
                marcar(`resumo|${hoje}`);
            }
        }

        if (mudou) {
            const limite = Date.now() - 3 * 86400000;
            for (const k of Object.keys(feitos))
                if (feitos[k] < limite)
                    delete feitos[k];
            avisados.feitos = feitos;
        }
    }

    Timer {
        running: root.lembretesAtivos && root.loaded
        repeat: true
        interval: 30000
        triggeredOnStart: true
        onTriggered: root.verificar()
    }

    onEventsChanged: Qt.callLater(verificar)

    FileView {
        path: `${root.home}/.local/state/eclipse/gcal-avisados.json`
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: avisados

            property var feitos: ({})
        }
    }

    Process {
        id: proc

        command: [`${root.home}/.local/state/eclipse/gcal-venv/bin/python`, `${root.home}/.config/eclipse/gcal/gcal-events.py`]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim())
                    return;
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

    FileView {
        path: `${root.home}/.config/eclipse/google-calendar.json`
        watchChanges: true
        onFileChanged: {
            reload();
            root.reload();
        }
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: config

            property var calendars: []
            property var lembretes: ({})
        }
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
