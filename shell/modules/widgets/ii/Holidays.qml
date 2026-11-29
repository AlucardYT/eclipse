pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    readonly property bool enabled: false
    readonly property var byDayKey: ({})

    function ensureYear(ano: int): void {}
    function holidayNameForDate(d: var): string {
        return "";
    }
}
