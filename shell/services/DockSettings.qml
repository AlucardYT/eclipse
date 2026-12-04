pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias showOnHover: adapter.showOnHover
    property alias maxSlots: adapter.maxSlots
    property alias dragThreshold: adapter.dragThreshold
    property alias pinnedApps: adapter.pinnedApps
    property alias pinned: adapter.pinned
    property alias showOnEmpty: adapter.showOnEmpty
    property alias iconTint: adapter.iconTint
    property alias iconFill: adapter.iconFill
    property alias iconsEverywhere: adapter.iconsEverywhere
    property alias iconColour: adapter.iconColour
    property alias iconVariant: adapter.iconVariant

    readonly property color tintColour: {
        const p = Colours.palette;
        return iconColour === "secondary" ? p.m3secondary : iconColour === "tertiary" ? p.m3tertiary : p.m3primary;
    }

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

            property bool showOnHover: false
            property int maxSlots: 5
            property int dragThreshold: 50
            property list<string> pinnedApps: []
            property bool pinned: false
            property bool showOnEmpty: false
            property string iconTint: "original"
            property bool iconFill: false
            property bool iconsEverywhere: false
            property string iconColour: "primary"
            property string iconVariant: "auto"
        }
    }
}
