pragma Singleton

import QtQuick
import Quickshell
import qs.services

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
            onDismissed: root.close()
        }
    }
}
