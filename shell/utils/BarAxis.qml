pragma Singleton

import QtQuick
import Quickshell

// The bar edge a piece of the bar lays out for: the configured one, unless the Bar that
// holds it is a settings preview drawn along another edge (its `previewPosition`).
Singleton {
    function position(item: Item, configured: string): string {
        for (let p = item; p; p = p.parent) {
            const pos = p.previewPosition;
            if (typeof pos === "string" && pos.length > 0)
                return pos;
        }
        return configured;
    }

    function horizontal(item: Item, configured: string): bool {
        const pos = position(item, configured);
        return pos === "top" || pos === "bottom";
    }
}
