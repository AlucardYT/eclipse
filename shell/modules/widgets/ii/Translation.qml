pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.i18n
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
