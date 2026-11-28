pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property bool enabled: false
    readonly property var byDayKey: ({})

    function ensureYear(ano: int): void {}
    function holidayNameForDate(d: var): string {
        return "";
    }
}
