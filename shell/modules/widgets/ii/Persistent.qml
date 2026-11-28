pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Estado que os widgets do ii guardam entre sessões (timer, pomodoro, cronômetro, água), em
// ~/.local/state/eclipse/widgets-estado.json.
Singleton {
    id: root

    property bool ready: false
    readonly property alias states: adapter

    Timer {
        id: gravar

        interval: 300
        onTriggered: arquivo.writeAdapter()
    }

    FileView {
        id: arquivo

        path: `${Quickshell.env("HOME")}/.local/state/eclipse/widgets-estado.json`
        // sem watchChanges: o reload disparado pela própria escrita desfazia mudanças seguidas
        // (ex. running=true e logo start=agora: o start voltava a 0)
        onLoaded: root.ready = true
        // o loaded pode sair antes do handler ligar (leitura síncrona na criação): sem isto
        // ready ficava false e a água/timers nunca liam nem salvavam
        Component.onCompleted: Qt.callLater(() => root.ready = true)
        // grava depois (juntando mudanças seguidas): gravar na hora, dentro da própria
        // atribuição, fazia as atribuições seguintes no mesmo tick se perderem
        onAdapterUpdated: gravar.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            root.ready = true;
        }

        JsonAdapter {
            id: adapter

            property var sidebar: ({})
            property var overlay: ({})
            // lembrete de água (WaterReminderService): copos de hoje + histórico de 2 semanas
            property JsonObject water: JsonObject {
                property int glassesDrunk: 0
                property string lastDate: ""
                property real lastNotify: 0
                property string historyJson: "{}"
            }
            property JsonObject screenRecord: JsonObject {
                property bool active: false
            }
            property JsonObject timer: JsonObject {
                property JsonObject pomodoro: JsonObject {
                    property bool running: false
                    property int start: 0
                    property bool isBreak: false
                    property int cycle: 0
                    property string todayDate: ""
                    property int todayCount: 0
                }
                property JsonObject stopwatch: JsonObject {
                    property bool running: false
                    property real start: 0 // em 10 ms desde 1970: não cabe em int
                    property list<var> laps: []
                }
                property list<var> countdowns: []
                property JsonObject countdownDraft: JsonObject {
                    property int hours: 0
                    property int minutes: 5
                    property int seconds: 0
                }
            }
        }
    }
}
