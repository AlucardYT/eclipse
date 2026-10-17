pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Adaptado: lê as cores do Caelestia (~/.local/state/caelestia/scheme.json)
 * em vez do colors.json gerado pelo matugen do end-4.
 * Recarrega sozinho quando o Caelestia troca de wallpaper/esquema.
 */
Singleton {
    id: root
    property string filePath: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`

    function reapplyTheme() {
        themeFileView.reload()
    }

    function applyColors(fileContent) {
        let json
        try {
            json = JSON.parse(fileContent)
        } catch (e) {
            return
        }
        const colours = json.colours ?? {}
        for (const key in colours) {
            const m3Key = `m3${key}`
            if (Appearance.m3colors.hasOwnProperty(m3Key))
                Appearance.m3colors[m3Key] = `#${colours[key]}`
        }
        Appearance.m3colors.darkmode = json.mode ? json.mode === "dark" : (Appearance.m3colors.m3background.hslLightness < 0.5)
    }

    Timer {
        id: delayedFileRead
        interval: 100
        onTriggered: root.applyColors(themeFileView.text())
    }

    FileView {
        id: themeFileView
        path: root.filePath
        watchChanges: true
        onFileChanged: {
            this.reload()
            delayedFileRead.start()
        }
        onLoadedChanged: root.applyColors(themeFileView.text())
    }
}
