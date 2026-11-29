pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    readonly property var observedDate: new Date()

    function ageOn(pessoa: var, d: var): int {
        return 0;
    }
}
