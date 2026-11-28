pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services

// Widgets da tela de bloqueio (instâncias com local "bloqueio", postas pelo editor na camada
// Bloqueio): desenhados dentro do LockSurface, por cima do fundo e por baixo do cartão central.
// Só mostram; os de mídia aceitam clique (tocar/pausar), o resto não abre nada atrás do bloqueio.
Item {
    id: root

    required property string tela

    readonly property var ids: Widgets.instancias.filter(i => i.monitor === tela && i.local === "bloqueio" && Widgets.porTipo[i.tipo]).map(i => i.id)

    Repeater {
        model: ScriptModel {
            values: root.ids
        }

        Moldura {
            required property string modelData

            idInstancia: modelData
            editando: false
            pausado: false
            interativo: Widgets.porTipo[instancia.tipo]?.categoria === "Media" || (Widgets.porTipo[instancia.tipo]?.interativoNoBloqueio ?? false)
            larguraTela: root.width
            alturaTela: root.height
        }
    }
}
