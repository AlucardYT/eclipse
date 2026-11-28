pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Eventos do Google Calendar do Eclipse (services/GoogleCalendar.qml) no formato do ii.
Singleton {
    readonly property bool khalAvailable: true
    readonly property var events: (GoogleCalendar.events ?? []).map(e => ({
                title: e.title ?? e.summary ?? "",
                start: e.start ?? e.startDate,
                end: e.end ?? e.endDate,
                allDay: !!(e.allDay ?? e.isAllDay),
                location: e.location ?? "",
                color: e.color ?? ""
            }))

    function isAllDayEvent(e: var): bool {
        return !!e?.allDay;
    }
    function eventsForDay(d: var): var {
        const dia = new Date(d).toDateString();
        return events.filter(e => new Date(e.start).toDateString() === dia);
    }
}
