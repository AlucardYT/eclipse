pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.services

// Lays settings out as cards: toggles and sliders share rows, selectors that
// need the room (many options, colours, text, lists) take the whole width and
// come first, so the small cards pack without holes.
GridLayout {
    id: root

    required property var entries
    property var store: null
    property real minCell: 300

    signal focusMe(item: Item)

    function wide(e: var): bool {
        if (e.type === "text" || e.type === "list")
            return true;
        if (e.type !== "choice")
            return false;
        const opts = e.options ?? [];
        const iconic = opts.length > 0 && opts.every(o => !!o.icon);
        if (iconic)
            return false;
        return opts.length > 2 || opts.some(o => (o.label ?? "").length > 12);
    }

    // Iconic selectors with many options get two cells so the labels fit.
    function span(e: var): int {
        if (wide(e))
            return columns;
        return double(e) ? Math.min(2, columns) : 1;
    }

    function double(e: var): bool {
        return !wide(e) && e.type === "choice" && (e.options ?? []).length > 3;
    }

    readonly property var ordered: entries.filter(e => wide(e)).concat(entries.filter(e => double(e)), entries.filter(e => !wide(e) && !double(e)))

    Layout.fillWidth: true
    columns: Math.max(1, Math.min(3, Math.floor((width + columnSpacing) / (minCell + columnSpacing))))
    columnSpacing: Tokens.spacing.small
    rowSpacing: Tokens.spacing.small
    uniformCellWidths: true

    Repeater {
        model: root.ordered

        SettingRow {
            required property var modelData

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.columnSpan: root.span(modelData)
            tile: true
            store: root.store
            entry: modelData
            onFocusMe: item => root.focusMe(item)
        }
    }
}
