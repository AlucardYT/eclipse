pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.end4.common
import QtQuick
import Quickshell
import qs.services as C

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
