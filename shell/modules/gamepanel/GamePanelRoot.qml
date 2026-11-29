pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Scope {
    LazyLoader {
        active: GamePanel.open || GamePanel.closing

        Overlay {}
    }

    LazyLoader {
        active: GamePanelConfig.button("mira")

        Crosshair {}
    }

    Variants {
        model: Object.keys(GamePanel.windowDefs)

        delegate: LazyLoader {
            id: pinLoader

            required property string modelData

            active: !GamePanel.open && !GamePanel.closing && GamePanel.winOpen(modelData) && !!GamePanelConfig.win(modelData).pinned

            PinnedLayer {
                winId: pinLoader.modelData
            }
        }
    }
}
