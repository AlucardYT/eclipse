pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.i18n
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Hora e data no formato que os widgets do ii esperam. Segundos só enquanto algum widget
// pede (`use`), para não acordar a camada de widgets a cada segundo à toa.
Singleton {
    id: root

    property int use: 0
    readonly property alias clock: relogio
    readonly property bool doze: Units.twelveHourClock
    // nome usado pelos widgets do ii
    readonly property bool use12HourClock: doze
    readonly property string hours: doze ? String(((relogio.hours + 11) % 12) + 1) : String(relogio.hours).padStart(2, "0")
    readonly property string minutes: String(relogio.minutes).padStart(2, "0")
    readonly property string seconds: String(relogio.seconds).padStart(2, "0")
    readonly property string meridiem: relogio.hours < 12 ? "am" : "pm"
    readonly property string time: doze ? `${hours}:${minutes} ${meridiem.toUpperCase()}` : `${hours}:${minutes}`
    readonly property string date: Qt.formatDate(relogio.date, "dd/MM")
    readonly property string longDate: relogio.date.toLocaleDateString(Tr.locale, "dddd, d MMMM")
    readonly property string dayOfMonth: String(relogio.date.getDate())
    readonly property string dayNameShort: relogio.date.toLocaleDateString(Tr.locale, "ddd")

    SystemClock {
        id: relogio

        precision: root.use > 0 ? SystemClock.Seconds : SystemClock.Minutes
    }
}
