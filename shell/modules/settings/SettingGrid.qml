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

    // Same kinds sit together: big selectors, then switches, then sliders and the rest.
    readonly property var ordered: entries.filter(e => wide(e)).concat(entries.filter(e => double(e)), entries.filter(e => !wide(e) && !double(e) && e.type === "bool"), entries.filter(e => !wide(e) && !double(e) && e.type !== "bool"))

    // Each item's span, with the last card of a short row stretched to close the gap.
    readonly property var spans: {
        const out = ordered.map(e => span(e));
        let col = 0;
        for (let i = 0; i < out.length; i++) {
            if (col + out[i] > columns)
                col = 0;
            col += out[i];
            const next = out[i + 1];
            const rowEnds = next === undefined || col + next > columns || col === columns;
            if (rowEnds) {
                out[i] += columns - col;
                col = 0;
            }
        }
        return out;
    }

    Layout.fillWidth: true
    columns: Math.max(1, Math.min(3, Math.floor((width + columnSpacing) / (minCell + columnSpacing))))
    columnSpacing: Tokens.spacing.small
    rowSpacing: Tokens.spacing.small
    uniformCellWidths: true

    Repeater {
        model: root.ordered

        SettingRow {
            required property var modelData
            required property int index

            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.columnSpan: root.spans[index] ?? 1
            tile: true
            store: root.store
            entry: modelData
            onFocusMe: item => root.focusMe(item)
        }
    }
}
