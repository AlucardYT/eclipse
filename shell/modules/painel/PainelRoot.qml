pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Scope {
    LazyLoader {
        active: Painel.open || Painel.closing

        Overlay {}
    }

    LazyLoader {
        active: PainelConfig.button("mira")

        Crosshair {}
    }

    Variants {
        model: Object.keys(Painel.windowDefs)

        delegate: LazyLoader {
            id: pinLoader

            required property string modelData

            active: !Painel.open && !Painel.closing && Painel.winOpen(modelData) && !!PainelConfig.win(modelData).pinned

            PinnedLayer {
                winId: pinLoader.modelData
            }
        }
    }
}
