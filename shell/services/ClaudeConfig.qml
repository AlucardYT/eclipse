pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Configurações do provedor Claude (Anthropic) do AI Assistant.
// Ficam em ~/.config/caelestia/claude.json porque o schema de GlobalConfig.ai
// é compilado no plugin C++ e não aceita campos novos.
Singleton {
    id: root

    readonly property alias enabled: adapter.enabled
    // "subscription": usa o Claude Code (`claude -p`) logado na assinatura Pro/Max, sem chave
    // "api": chama a Messages API direto com a chave de API (pago por token)
    readonly property alias authMode: adapter.authMode
    readonly property bool useSubscription: adapter.authMode !== "api"
    readonly property alias apiKey: adapter.apiKey
    readonly property alias model: adapter.model
    readonly property alias effort: adapter.effort
    readonly property string baseUrl: (adapter.baseUrl || "https://api.anthropic.com").replace(/\/+$/, "")

    // Chave do arquivo ou, se vazia, a variável de ambiente ANTHROPIC_API_KEY
    readonly property string effectiveApiKey: adapter.apiKey || Quickshell.env("ANTHROPIC_API_KEY") || ""

    readonly property list<string> efforts: ["low", "medium", "high", "xhigh", "max"]

    function set(key: string, value: var): void {
        adapter[key] = value;
        fileView.writeAdapter();
    }

    FileView {
        id: fileView

        path: `${Quickshell.env("HOME")}/.config/caelestia/claude.json`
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
