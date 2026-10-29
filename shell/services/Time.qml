pragma Singleton

import QtQuick
import Quickshell
import Caelestia.I18n
import qs.i18n

Singleton {
    id: root

    // Quem mostra segundos segura uma Ref (components/misc/Ref.qml) enquanto aparece.
    // Sem nenhuma, o relógio acorda 1×/min: antes era 1×/s sempre, e cada segundo
    // escondido (barra sem segundos, dashboard fechado) redesenhava a janela das gavetas.
    property int refCount: 0
    property alias enabled: clock.enabled
    readonly property date date: clock.date
    readonly property int hours: clock.hours
    readonly property int minutes: clock.minutes
    readonly property int seconds: clock.seconds

    readonly property string timeStr: format(Units.twelveHourClock ? "hh:mm:A" : "hh:mm")
    readonly property list<string> timeComponents: timeStr.split(":")
    readonly property string hourStr: timeComponents[0] ?? ""
    readonly property string minuteStr: timeComponents[1] ?? ""
    readonly property string amPmStr: timeComponents[2] ?? ""

    function format(fmt: string): string {
        return clock.date.toLocaleString(Tr.locale, fmt);
    }

    SystemClock {
        id: clock

        precision: root.refCount > 0 ? SystemClock.Seconds : SystemClock.Minutes
    }
}
