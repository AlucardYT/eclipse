pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.i18n

// Configurações do Dock (portado do op-caelestia-shell).
// Ficam em ~/.config/eclipse/dock.json porque o schema do GlobalConfig
// é compilado no plugin C++ e não tem a seção "dock".
Singleton {
    id: root

    property alias enabled: adapter.enabled
    property alias showOnHover: adapter.showOnHover
    property alias maxSlots: adapter.maxSlots
    property alias dragThreshold: adapter.dragThreshold
    property alias pinnedApps: adapter.pinnedApps
    property alias folders: adapter.folders
    property alias allAppsFolder: adapter.allAppsFolder

    // Pastas por categoria (categorias freedesktop), na ordem em que aparecem no dock.
    // id "*" = pasta com todos os apps em ordem alfabética.
    readonly property var folderDefs: [
        { id: "Game", name: Tr.tr("Jogos"), icon: "sports_esports" },
        { id: "Network", name: Tr.tr("Internet"), icon: "language" },
        { id: "Development", name: Tr.tr("Desenvolvimento"), icon: "code" },
        { id: "AudioVideo", name: Tr.tr("Multimídia"), icon: "movie" },
        { id: "Graphics", name: Tr.tr("Gráficos"), icon: "palette" },
        { id: "Office", name: Tr.tr("Escritório"), icon: "description" },
        { id: "Education", name: Tr.tr("Educação"), icon: "school" },
        { id: "System", name: Tr.tr("Sistema"), icon: "settings" },
        { id: "Utility", name: Tr.tr("Utilitários"), icon: "build" }
    ]

    function setFolder(id: string, on: bool): void {
        // Mantém a ordem de folderDefs
        const cur = folders;
        folders = folderDefs.map(d => d.id).filter(f => f === id ? on : cur.includes(f));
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

            property bool enabled: true
            property bool showOnHover: false
            property int maxSlots: 5
            property int dragThreshold: 50
            property list<string> pinnedApps: []
            property list<string> folders: ["Game", "Network", "Development"]
            property bool allAppsFolder: true
        }
    }
}
