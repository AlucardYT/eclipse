pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property var observedDate: new Date()

    function ageOn(pessoa: var, d: var): int {
        return 0;
    }
}
