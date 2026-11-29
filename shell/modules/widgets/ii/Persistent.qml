pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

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
        onLoaded: root.ready = true
        Component.onCompleted: Qt.callLater(() => root.ready = true)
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
                    property real start: 0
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
