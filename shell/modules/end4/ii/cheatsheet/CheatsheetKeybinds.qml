pragma ComponentBehavior: Bound

import qs.modules.end4.services
import qs.modules.end4.common
import qs.modules.end4.common.functions
import qs.modules.end4.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: root
    property real padding: 4
    implicitWidth: QsWindow?.window?.screen.width * 0.8 ?? 0
    implicitHeight: QsWindow?.window?.screen.height * 0.8 ?? 0

    StyledFlickable {
        id: flickable
        clip: true
        anchors.fill: parent
        anchors.margins: Appearance.rounding.small
        contentWidth: width
        contentHeight: masonry.implicitHeight
        onWidthChanged: masonry.queueLayout()

        // Masonry: each category goes into the currently shortest column
        Item {
            id: masonry
            width: flickable.width
            property real spacing: 10

            function queueLayout() {
                Qt.callLater(relayout);
            }

            // Shortest-column placement; columns are as wide as their widest category
            function place(items, cols) {
                const heights = new Array(cols).fill(0);
                const widths = new Array(cols).fill(0);
                const slots = items.map(item => {
                    const col = heights.indexOf(Math.min(...heights));
                    const slot = { item: item, col: col, y: heights[col] };
                    heights[col] += item.implicitHeight + spacing;
                    widths[col] = Math.max(widths[col], item.implicitWidth);
                    return slot;
                });
                const totalWidth = widths.reduce((sum, w) => sum + w, 0) + spacing * (cols - 1);
                return { slots: slots, heights: heights, widths: widths, totalWidth: totalWidth };
            }

            function relayout() {
                const items = [];
                for (let i = 0; i < categoryRepeater.count; i++) {
                    const item = categoryRepeater.itemAt(i);
                    if (item && item.visible) items.push(item);
                }
                if (items.length === 0) return;
                let layout = place(items, 1);
                for (let cols = items.length; cols > 1; cols--) {
                    const candidate = place(items, cols);
                    if (candidate.totalWidth <= width) {
                        layout = candidate;
                        break;
                    }
                }
                const offsets = [0];
                for (let c = 1; c < layout.widths.length; c++)
                    offsets.push(offsets[c - 1] + layout.widths[c - 1] + spacing);
                for (const slot of layout.slots) {
                    slot.item.x = offsets[slot.col];
                    slot.item.y = slot.y;
                }
                implicitHeight = Math.max(...layout.heights.map(h => h - spacing));
            }

            Repeater {
                id: categoryRepeater
                model: [...HyprlandKeybinds.keybindCategories, ""]
                onItemAdded: masonry.queueLayout()
                onItemRemoved: masonry.queueLayout()
                delegate: CheatsheetKeybindsCategory {
                    required property var modelData
                    categoryName: modelData
                    onImplicitWidthChanged: masonry.queueLayout()
                    onImplicitHeightChanged: masonry.queueLayout()
                    onVisibleChanged: masonry.queueLayout()
                }
            }
        }
    }

    ScrollEdgeFade {
        target: flickable
        vertical: true
        color: Appearance.colors.colLayer0Base
    }
}
