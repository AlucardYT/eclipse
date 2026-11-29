pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias enabled: adapter.enabled
    property alias showOnHover: adapter.showOnHover
    property alias maxSlots: adapter.maxSlots
    property alias dragThreshold: adapter.dragThreshold
    property alias pinnedApps: adapter.pinnedApps

    FileView {
        id: fileView

        path: `${Quickshell.env("HOME")}/.config/eclipse/dock.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool enabled: true
            property bool showOnHover: false
            property int maxSlots: 5
            property int dragThreshold: 50
            property list<string> pinnedApps: []
        }
    }
}
