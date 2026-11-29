import QtQuick
import qs.services
import qs.modules.widgets.ii

QtObject {
    id: root

    readonly property date today: DateTime.clock.date
    readonly property var locale: Qt.locale()
    readonly property int firstDay: ((Config.options?.time?.firstDayOfWeek ?? 6) + 1) % 7

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    function isToday(date) {
        return root.sameDay(date, root.today);
    }

    function isWeekend(date) {
        const d = date.getDay();
        return d === 0 || d === 6;
    }

    function startOfWeek(date) {
        const start = new Date(date.getFullYear(), date.getMonth(), date.getDate());
        start.setDate(start.getDate() - ((start.getDay() - root.firstDay + 7) % 7));
        return start;
    }

    function weekOf(date) {
        const start = root.startOfWeek(date);
        const days = [];
        for (let i = 0; i < 7; i++)
            days.push(new Date(start.getFullYear(), start.getMonth(), start.getDate() + i));
        return days;
    }

    readonly property var currentWeek: root.weekOf(root.today)

    function monthCells(date) {
        const first = new Date(date.getFullYear(), date.getMonth(), 1);
        const last = new Date(date.getFullYear(), date.getMonth() + 1, 0);
        const start = root.startOfWeek(first);
        const cells = [];
        const cursor = new Date(start);
        while (cursor <= last || cells.length % 7 !== 0) {
            cells.push(new Date(cursor));
            cursor.setDate(cursor.getDate() + 1);
        }
        return cells;
    }

    readonly property var currentMonthCells: root.monthCells(root.today)

    readonly property var narrowDayNames: root.currentWeek.map(d => root.locale.dayName(d.getDay(), Locale.NarrowFormat))

    function weekNumber(date) {
        const d = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
        const day = d.getUTCDay() || 7;
        d.setUTCDate(d.getUTCDate() + 4 - day);
        const yearStart = new Date(Date.UTC(d.getUTCFullYear(), 0, 1));
        return Math.ceil(((d - yearStart) / 86400000 + 1) / 7);
    }

    function dayOfYear(date) {
        const start = new Date(date.getFullYear(), 0, 1);
        return Math.round((new Date(date.getFullYear(), date.getMonth(), date.getDate()) - start) / 86400000) + 1;
    }

    function daysInYear(date) {
        const y = date.getFullYear();
        return (y % 4 === 0 && y % 100 !== 0) || y % 400 === 0 ? 366 : 365;
    }

    function eventsFor(date) {
        if (!CalendarService.khalAvailable)
            return [];
        return CalendarService.eventsForDay(date) ?? [];
    }

    function eventTime(event) {
        if (CalendarService.isAllDayEvent(event))
            return Translation.tr("All day");
        return Qt.locale().toString(event.startDate, Config.options?.time?.format ?? "hh:mm");
    }

    readonly property var nextEvent: {
        const now = DateTime.clock.date;
        for (let i = 0; i < 7; i++) {
            const day = new Date(now.getFullYear(), now.getMonth(), now.getDate() + i);
            const events = root.eventsFor(day);
            for (const event of events) {
                if (event.endDate >= now)
                    return event;
            }
        }
        return null;
    }
}
