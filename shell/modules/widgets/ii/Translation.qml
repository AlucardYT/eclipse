pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.i18n
Singleton {
    id: root

    readonly property string languageCode: Tr.language
    readonly property bool isPortuguese: Tr.language.startsWith("pt")
    property var pt: ({})

    function tr(texto: string): string {
        if (isPortuguese && pt[texto] !== undefined)
            return pt[texto];
        return Tr.tr(texto);
    }

    function dayInitials(weekStartsSunday: bool): var {
        const dayCount = weekStartsSunday ? [7, 1, 2, 3, 4, 5, 6] : [1, 2, 3, 4, 5, 6, 7];
        return dayCount.map(d => Tr.locale.dayName(d, Locale.NarrowFormat).toUpperCase());
    }
    function monthNames(): var {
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
