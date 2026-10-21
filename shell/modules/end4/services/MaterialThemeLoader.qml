pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.end4.common
import QtQuick
import Quickshell
import qs.services as C

/**
 * Adaptado: as cores do end-4 seguem a paleta do Caelestia (Colours.palette) ao vivo,
 * inclusive a prévia do seletor de wallpaper, em vez do colors.json gerado pelo matugen.
 */
Singleton {
    id: root

    function reapplyTheme() {
        const m3 = Appearance.m3colors;
        for (const key of Object.keys(m3)) {
            if (key.startsWith("m3") && !key.endsWith("Changed") && C.Colours.palette[key] !== undefined)
                m3[key] = Qt.binding(() => C.Colours.palette[key]);
        }
        m3.darkmode = Qt.binding(() => !C.Colours.light);
    }
}
