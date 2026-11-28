pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    readonly property var contacts: []

    function openDialer(n: string): void {}
    function composeSms(n: string): void {}
}
