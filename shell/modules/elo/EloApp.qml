pragma Singleton

import QtQuick
import Quickshell
import qs.services

// App do Elo dentro do shell (janela do Quickshell, como o Nexus). Uma janela só:
// abrir de novo traz a mesma. Abre por Elo.openApp() ou `qs -c eclipse ipc call elo app`.
Singleton {
    id: root

    property var current: null

    function open(): void {
        if (current) {
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "title:^Elo$" })` : "focuswindow title:^Elo$");
            return;
        }
        current = winComp.createObject(dummy);
    }

    function close(): void {
        current?.destroy();
        current = null;
    }

    QtObject {
        id: dummy
    }

    Component {
        id: winComp

        EloWindow {
            id: win

            Component.onDestruction: if (root.current === win)
                root.current = null
            onFechar: root.close()
        }
    }
}
