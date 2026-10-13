pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Opções extras do shell que não cabem no schema compilado do GlobalConfig.
// Ficam em ~/.config/caelestia/extras.json (mesmo esquema do DockSettings).
Singleton {
    id: root

    // Primeiro bloqueio depois de ligar o PC usa a tela de boot (os outros, a clássica)
    property alias firstBootLock: adapter.firstBootLock
    // Intro animada (anéis + saudação) antes dessa tela
    property alias introEnabled: adapter.introEnabled
    // Sons do primeiro boot (intro e ao desbloquear)
    property alias introSound: adapter.introSound
    // Sons novos também nos bloqueios normais
    property alias modernSounds: adapter.modernSounds
    // Apps abertos ao iniciar a sessão: [{ name, id?, command?, enabled }]
    property alias autostart: adapter.autostart
    // Não salvo: segura o wallpaper escondido no começo da sessão até o Lock decidir
    // se é o primeiro boot, pra ele não aparecer antes da intro
    property bool bootHold: true

    Timer {
        running: root.bootHold
        interval: 10000
        onTriggered: root.bootHold = false
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/caelestia/extras.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool firstBootLock: true
            property bool introEnabled: true
            property bool introSound: true
            property bool modernSounds: false
            property var autostart: []
        }
    }
}
