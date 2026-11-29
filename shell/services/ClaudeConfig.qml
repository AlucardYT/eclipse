pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property alias enabled: adapter.enabled
    readonly property alias authMode: adapter.authMode
    readonly property bool useSubscription: adapter.authMode !== "api"
    readonly property alias apiKey: adapter.apiKey
    readonly property alias model: adapter.model
    readonly property alias effort: adapter.effort
    readonly property string baseUrl: (adapter.baseUrl || "https://api.anthropic.com").replace(/\/+$/, "")

    readonly property string effectiveApiKey: adapter.apiKey || Quickshell.env("ANTHROPIC_API_KEY") || ""

    readonly property list<string> efforts: ["low", "medium", "high", "xhigh", "max"]

    function set(key: string, value: var): void {
        adapter[key] = value;
        fileView.writeAdapter();
    }

    FileView {
        id: fileView

        path: `${Quickshell.env("HOME")}/.config/eclipse/claude.json`
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool enabled: false
            property string authMode: "subscription"
            property string apiKey: ""
            property string model: "claude-opus-5-5"
            property string effort: "medium"
            property string baseUrl: "https://api.anthropic.com"
        }
    }
}
