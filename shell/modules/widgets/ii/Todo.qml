pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
    id: root

    property alias list: adapter.list
    readonly property var doneTasks: list.filter(t => t.done)

    function addTask(texto: string): void {
        list = [...list, { content: texto, done: false }];
    }
    function markDone(i: int): void {
        const l = [...list];
        if (l[i]) {
            l[i] = Object.assign({}, l[i], { done: true });
            list = l;
        }
    }
    function markUnfinished(i: int): void {
        const l = [...list];
        if (l[i]) {
            l[i] = Object.assign({}, l[i], { done: false });
            list = l;
        }
    }
    function deleteItem(i: int): void {
        list = list.filter((_, j) => j !== i);
    }

    Timer {
        id: writeTodo

        interval: 300
        onTriggered: todoFile.writeAdapter()
    }

    FileView {
        id: todoFile

        path: `${Quickshell.env("HOME")}/.config/eclipse/tarefas.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeTodo.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property var list: []
        }
    }
}
