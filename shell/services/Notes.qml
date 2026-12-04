pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias list: adapter.list

    function add(): int {
        list = [{ id: Date.now(), text: "" }, ...list];
        return 0;
    }

    function update(i: int, text: string): void {
        const l = [...list];
        if (!l[i] || l[i].text === text)
            return;
        l[i] = Object.assign({}, l[i], { text, updated: Date.now() });
        list = l;
    }

    function remove(i: int): void {
        list = list.filter((_, j) => j !== i);
    }

    function title(note: var): string {
        const line = String(note?.text ?? "").split("\n").find(l => l.trim()) ?? "";
        return line.trim();
    }

    Timer {
        id: writeNotes

        interval: 400
        onTriggered: notesFile.writeAdapter()
    }

    FileView {
        id: notesFile

        path: `${Quickshell.env("HOME")}/.config/eclipse/notes.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeNotes.restart()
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
