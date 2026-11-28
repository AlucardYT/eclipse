pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.i18n
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Os widgets do ii trazem textos em inglês. Em português usam traducao-pt.json (ao lado);
// o que não estiver lá passa pelo tradutor do Eclipse.
Singleton {
    id: root

    readonly property string languageCode: Tr.language
    readonly property bool emPortugues: Tr.language.startsWith("pt")
    property var pt: ({})

    function tr(texto: string): string {
        if (emPortugues && pt[texto] !== undefined)
            return pt[texto];
        return Tr.tr(texto);
    }

    // iniciais dos dias no idioma da interface (Qt: 1 = segunda … 7 = domingo)
    function iniciaisDias(comecaNoDomingo: bool): var {
        const dias = comecaNoDomingo ? [7, 1, 2, 3, 4, 5, 6] : [1, 2, 3, 4, 5, 6, 7];
        return dias.map(d => Tr.locale.dayName(d, Locale.NarrowFormat).toUpperCase());
    }
    function nomesMeses(): var {
        return [...Array(12).keys()].map(m => Tr.locale.monthName(m, Locale.LongFormat).toUpperCase());
    }

    FileView {
        path: Qt.resolvedUrl("traducao-pt.json")
        blockLoading: true
        onLoaded: {
            try {
                root.pt = JSON.parse(text());
            } catch (e) {
                console.warn("Widgets: traducao-pt.json inválido", e);
            }
        }
    }
}
