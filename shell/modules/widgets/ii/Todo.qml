pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Lista de tarefas simples, guardada em ~/.config/eclipse/tarefas.json.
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
        id: gravarTodo

        interval: 300
        onTriggered: arquivoTodo.writeAdapter()
    }

    FileView {
        id: arquivoTodo

        path: `${Quickshell.env("HOME")}/.config/eclipse/tarefas.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: gravarTodo.restart() // gravar com atraso (ver Persistent.qml)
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
