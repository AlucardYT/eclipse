pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Tudo que desenha o painel. Fechado e sem nada fixado = nada carregado.
Scope {
    LazyLoader {
        active: Painel.open || Painel.closing

        Overlay {}
    }

    // sobreposições que ficam com o painel fechado (cada uma só existe ligada)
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
