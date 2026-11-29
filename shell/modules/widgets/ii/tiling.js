.pragma library

var EPS = 0.0015;

var SIDES = ["left", "top", "right", "bottom"];
var OPPOSITE = {
    left: "right",
    right: "left",
    top: "bottom",
    bottom: "top"
};

function makeRect(x, y, w, h) {
    return {
        x: x,
        y: y,
        width: w,
        height: h
    };
}

function rectContains(r, px, py) {
    if (!r) return false;
    return px >= r.x && px < r.x + r.width && py >= r.y && py < r.y + r.height;
}

function rectCenter(r) {
    return {
        x: r.x + r.width / 2,
        y: r.y + r.height / 2
    };
}

function rectsEqual(a, b, tolerance) {
    var t = tolerance === undefined ? 1 : tolerance;
    if (!a || !b) return false;
    return Math.abs(a.x - b.x) <= t && Math.abs(a.y - b.y) <= t && Math.abs(a.width - b.width) <= t && Math.abs(a.height - b.height) <= t;
}

function rectDistance(r, px, py) {
    var dx = Math.max(r.x - px, 0, px - (r.x + r.width));
    var dy = Math.max(r.y - py, 0, py - (r.y + r.height));
    return Math.sqrt(dx * dx + dy * dy);
}

function insetRect(r, amount) {
    if (!r) return makeRect(0, 0, 0, 0);
    return makeRect(r.x + amount, r.y + amount, Math.max(0, r.width - 2 * amount), Math.max(0, r.height - 2 * amount));
}

function clamp(v, lo, hi) {
    return v < lo ? lo : (v > hi ? hi : v);
}

function monitorLogicalRect(monitor) {
    if (!monitor) return makeRect(0, 0, 0, 0);
    var scale = monitor.scale > 0 ? monitor.scale : 1;
    var rotated = (monitor.transform % 2) === 1;
    var w = (rotated ? monitor.height : monitor.width) / scale;
    var h = (rotated ? monitor.width : monitor.height) / scale;
    return makeRect(monitor.x ?? 0, monitor.y ?? 0, w, h);
}

function usableArea(monitor) {
    var full = monitorLogicalRect(monitor);
    var res = monitor?.reserved ?? [0, 0, 0, 0];
    var left = res[0] ?? 0;
    var top = res[1] ?? 0;
    var right = res[2] ?? 0;
    var bottom = res[3] ?? 0;
    return makeRect(full.x + left, full.y + top, Math.max(0, full.width - left - right), Math.max(0, full.height - top - bottom));
}

function firstCssValue(css, fallback) {
    if (typeof css !== "string") return fallback;
    var first = parseFloat(css.trim().split(/\s+/)[0]);
    return isNaN(first) ? fallback : first;
}

function normalizeGaps(gaps) {
    return {
        outer: Math.max(0, gaps?.outer ?? 0),
        inner: Math.max(0, gaps?.inner ?? 0)
    };
}

function normalizeZone(zone) {
    var x = clamp(Number(zone?.x ?? 0), 0, 1);
    var y = clamp(Number(zone?.y ?? 0), 0, 1);
    var w = clamp(Number(zone?.w ?? 0), 0, 1 - x);
    var h = clamp(Number(zone?.h ?? 0), 0, 1 - y);
    var out = {
        x: x,
        y: y,
        w: w,
        h: h
    };
    if (zone?.label) out.label = String(zone.label);
    return out;
}

function sanitizeZones(zones, minSize) {
    var min = minSize === undefined ? 0.02 : minSize;
    var list = zones ? Array.from(zones) : [];
    var out = [];
    for (var i = 0; i < list.length; i++) {
        var z = normalizeZone(list[i]);
        if (z.w < min || z.h < min) continue;
        out.push(z);
    }
    return out;
}

function zoneEdge(zone, side) {
    switch (side) {
    case "left":
        return zone.x;
    case "right":
        return zone.x + zone.w;
    case "top":
        return zone.y;
    case "bottom":
        return zone.y + zone.h;
    }
    return NaN;
}

function zoneRect(zone, usable, gaps) {
    var z = normalizeZone(zone);
    var g = normalizeGaps(gaps);

    var left = usable.x + z.x * usable.width;
    var top = usable.y + z.y * usable.height;
    var right = usable.x + (z.x + z.w) * usable.width;
    var bottom = usable.y + (z.y + z.h) * usable.height;

    left += (z.x <= EPS) ? g.outer : g.inner;
    top += (z.y <= EPS) ? g.outer : g.inner;
    right -= (z.x + z.w >= 1 - EPS) ? g.outer : g.inner;
    bottom -= (z.y + z.h >= 1 - EPS) ? g.outer : g.inner;

    return makeRect(Math.round(left), Math.round(top), Math.max(0, Math.round(right - left)), Math.max(0, Math.round(bottom - top)));
}

function zoneRects(zones, usable, gaps) {
    var list = zones ? Array.from(zones) : [];
    var out = [];
    for (var i = 0; i < list.length; i++) out.push(zoneRect(list[i], usable, gaps));
    return out;
}

function pointToFraction(usable, px, py) {
    if (!usable || usable.width <= 0 || usable.height <= 0) return null;
    return {
        x: (px - usable.x) / usable.width,
        y: (py - usable.y) / usable.height
    };
}

function zoneIndexAt(zones, usable, px, py) {
    var f = pointToFraction(usable, px, py);
    if (!f) return -1;
    var list = zones ? Array.from(zones) : [];
    for (var i = 0; i < list.length; i++) {
        var z = normalizeZone(list[i]);
        if (f.x >= z.x && f.x < z.x + z.w && f.y >= z.y && f.y < z.y + z.h) return i;
    }
    return -1;
}

function nearestZoneIndex(zones, usable, px, py) {
    var hit = zoneIndexAt(zones, usable, px, py);
    if (hit >= 0) return hit;
    var f = pointToFraction(usable, px, py);
    if (!f) return -1;
    var list = zones ? Array.from(zones) : [];
    var best = -1;
    var bestDist = Infinity;
    for (var i = 0; i < list.length; i++) {
        var z = normalizeZone(list[i]);
        var d = rectDistance(makeRect(z.x, z.y, z.w, z.h), f.x, f.y);
        if (d < bestDist) {
            bestDist = d;
            best = i;
        }
    }
    return best;
}

function zoneIndexForRect(zones, usable, gaps, rect, tolerance) {
    var t = tolerance === undefined ? 4 : tolerance;
    var rects = zoneRects(zones, usable, gaps);
    for (var i = 0; i < rects.length; i++) {
        if (rectsEqual(rects[i], rect, t)) return i;
    }
    return -1;
}

function normalizeDirection(direction) {
    switch (direction) {
    case "l":
    case "left":
        return "left";
    case "r":
    case "right":
        return "right";
    case "u":
    case "up":
    case "top":
        return "up";
    case "d":
    case "down":
    case "bottom":
        return "down";
    }
    return "";
}

function edgeZoneIndex(zones, direction) {
    var dir = normalizeDirection(direction);
    var list = zones ? Array.from(zones) : [];
    if (!dir || list.length === 0) return -1;

    var horizontal = (dir === "left" || dir === "right");
    var best = -1;
    var bestEdge = Infinity;
    var bestOffset = Infinity;
    for (var i = 0; i < list.length; i++) {
        var z = normalizeZone(list[i]);
        var edge = (dir === "left") ? z.x : (dir === "right") ? 1 - (z.x + z.w) : (dir === "up") ? z.y : 1 - (z.y + z.h);
        var center = horizontal ? z.y + z.h / 2 : z.x + z.w / 2;
        var offset = Math.abs(center - 0.5);
        if (edge < bestEdge - EPS || (Math.abs(edge - bestEdge) <= EPS && offset < bestOffset)) {
            best = i;
            bestEdge = edge;
            bestOffset = offset;
        }
    }
    return best;
}

function resolveDirection(zones, fromIndex, direction) {
    var dir = normalizeDirection(direction);
    var list = zones ? Array.from(zones) : [];
    if (!dir || list.length === 0) return -1;
    if (fromIndex < 0 || fromIndex >= list.length) return edgeZoneIndex(list, dir);

    var from = normalizeZone(list[fromIndex]);
    var horizontal = (dir === "left" || dir === "right");
    var forward = (dir === "right" || dir === "down");

    var a0 = horizontal ? from.y : from.x;
    var a1 = a0 + (horizontal ? from.h : from.w);
    var fromEdge = forward ? zoneEdge(from, horizontal ? "right" : "bottom") : zoneEdge(from, horizontal ? "left" : "top");

    var best = -1;
    var bestGap = Infinity;
    var bestOffset = Infinity;
    for (var i = 0; i < list.length; i++) {
        if (i === fromIndex) continue;
        var z = normalizeZone(list[i]);
        var b0 = horizontal ? z.y : z.x;
        var b1 = b0 + (horizontal ? z.h : z.w);
        if (Math.min(a1, b1) - Math.max(a0, b0) <= EPS) continue;

        var near = forward ? zoneEdge(z, horizontal ? "left" : "top") : zoneEdge(z, horizontal ? "right" : "bottom");
        var gap = forward ? (near - fromEdge) : (fromEdge - near);
        if (gap < -EPS) continue;

        var offset = Math.abs((a0 + a1) / 2 - (b0 + b1) / 2);
        if (gap < bestGap - EPS || (Math.abs(gap - bestGap) <= EPS && offset < bestOffset)) {
            best = i;
            bestGap = gap;
            bestOffset = offset;
        }
    }
    return best >= 0 ? best : fromIndex;
}

function sharedEdgeNeighbours(zones, index, side, tolerance) {
    var t = tolerance === undefined ? EPS : tolerance;
    var list = zones ? Array.from(zones) : [];
    if (index < 0 || index >= list.length || !OPPOSITE[side]) return [];

    var self = normalizeZone(list[index]);
    var line = zoneEdge(self, side);
    var horizontal = (side === "left" || side === "right");
    var a0 = horizontal ? self.y : self.x;
    var a1 = a0 + (horizontal ? self.h : self.w);

    var out = [];
    for (var i = 0; i < list.length; i++) {
        if (i === index) continue;
        var z = normalizeZone(list[i]);
        if (Math.abs(zoneEdge(z, OPPOSITE[side]) - line) > t) continue;
        var b0 = horizontal ? z.y : z.x;
        var b1 = b0 + (horizontal ? z.h : z.w);
        if (Math.min(a1, b1) - Math.max(a0, b0) <= EPS) continue;
        out.push(i);
    }
    return out;
}

function edgeGroup(zones, index, side, tolerance) {
    var t = tolerance === undefined ? EPS : tolerance;
    var list = zones ? Array.from(zones) : [];
    var group = {
        line: NaN,
        side: side,
        leading: [],
        trailing: []
    };
    if (index < 0 || index >= list.length || !OPPOSITE[side]) return group;

    group.line = zoneEdge(normalizeZone(list[index]), side);
    for (var i = 0; i < list.length; i++) {
        var z = normalizeZone(list[i]);
        if (Math.abs(zoneEdge(z, side) - group.line) <= t) group.leading.push(i);
        else if (Math.abs(zoneEdge(z, OPPOSITE[side]) - group.line) <= t) group.trailing.push(i);
    }
    return group;
}

function edgeAt(rect, px, py, tolerancePx) {
    var t = tolerancePx === undefined ? 8 : tolerancePx;
    if (!rect) return "";
    var withinY = py >= rect.y - t && py <= rect.y + rect.height + t;
    var withinX = px >= rect.x - t && px <= rect.x + rect.width + t;
    if (withinY && Math.abs(px - rect.x) <= t) return "left";
    if (withinY && Math.abs(px - (rect.x + rect.width)) <= t) return "right";
    if (withinX && Math.abs(py - rect.y) <= t) return "top";
    if (withinX && Math.abs(py - (rect.y + rect.height)) <= t) return "bottom";
    return "";
}

function edgeFraction(usable, gaps, side, pixel) {
    var g = normalizeGaps(gaps);
    var horizontal = (side === "left" || side === "right");
    var origin = horizontal ? usable.x : usable.y;
    var span = horizontal ? usable.width : usable.height;
    if (!(span > 0)) return NaN;
    var near = (side === "left" || side === "top");
    return (pixel + (near ? -g.inner : g.inner) - origin) / span;
}

function edgeBounds(zone, side, min) {
    var z = normalizeZone(zone);
    switch (side) {
    case "left":
        return {
            lo: 0,
            hi: z.x + z.w - min
        };
    case "right":
        return {
            lo: z.x + min,
            hi: 1
        };
    case "top":
        return {
            lo: 0,
            hi: z.y + z.h - min
        };
    case "bottom":
        return {
            lo: z.y + min,
            hi: 1
        };
    }
    return {
        lo: 0,
        hi: 1
    };
}

function zoneWithEdge(zone, side, value) {
    var z = normalizeZone(zone);
    var out = {
        x: z.x,
        y: z.y,
        w: z.w,
        h: z.h
    };
    switch (side) {
    case "left":
        out.x = value;
        out.w = (z.x + z.w) - value;
        break;
    case "right":
        out.w = value - z.x;
        break;
    case "top":
        out.y = value;
        out.h = (z.y + z.h) - value;
        break;
    case "bottom":
        out.h = value - z.y;
        break;
    }
    if (z.label) out.label = z.label;
    return normalizeZone(out);
}

function moveEdge(zones, index, side, fraction, minSize) {
    var min = minSize === undefined ? 0.05 : minSize;
    var list = zones ? Array.from(zones) : [];
    var group = edgeGroup(list, index, side);
    if (isNaN(group.line) || group.trailing.length === 0) return null;

    var facing = OPPOSITE[side];
    var lo = 0;
    var hi = 1;
    var i;
    var bounds;
    for (i = 0; i < group.leading.length; i++) {
        bounds = edgeBounds(list[group.leading[i]], side, min);
        lo = Math.max(lo, bounds.lo);
        hi = Math.min(hi, bounds.hi);
    }
    for (i = 0; i < group.trailing.length; i++) {
        bounds = edgeBounds(list[group.trailing[i]], facing, min);
        lo = Math.max(lo, bounds.lo);
        hi = Math.min(hi, bounds.hi);
    }
    if (lo > hi) return null;

    var target = clamp(fraction, lo, hi);
    if (isNaN(target) || Math.abs(target - group.line) <= EPS) return null;

    var out = list.slice();
    for (i = 0; i < group.leading.length; i++) out[group.leading[i]] = zoneWithEdge(list[group.leading[i]], side, target);
    for (i = 0; i < group.trailing.length; i++) out[group.trailing[i]] = zoneWithEdge(list[group.trailing[i]], facing, target);
    return out;
}

function positionLabel(zone) {
    var z = normalizeZone(zone);
    var cx = z.x + z.w / 2;
    var cy = z.y + z.h / 2;
    var vertical = cy < 1 / 3 ? "Top" : (cy > 2 / 3 ? "Bottom" : "");
    var horizontal = cx < 1 / 3 ? "left" : (cx > 2 / 3 ? "right" : "");
    if (vertical && horizontal) return vertical + " " + horizontal;
    if (vertical) return vertical;
    if (horizontal) return horizontal.charAt(0).toUpperCase() + horizontal.slice(1);
    return "Center";
}

function labelFor(zone) {
    return zone?.label ? String(zone.label) : positionLabel(zone);
}

function gridZones(cols, rows) {
    var c = Math.max(1, Math.round(cols));
    var r = Math.max(1, Math.round(rows));
    var out = [];
    for (var row = 0; row < r; row++) {
        for (var col = 0; col < c; col++) {
            out.push({
                x: col / c,
                y: row / r,
                w: 1 / c,
                h: 1 / r
            });
        }
    }
    return out;
}

function columnZones(fractions) {
    var out = [];
    var x = 0;
    for (var i = 0; i < fractions.length; i++) {
        out.push({
            x: x,
            y: 0,
            w: fractions[i],
            h: 1
        });
        x += fractions[i];
    }
    return out;
}

var PRESETS = {
    kde: [
        {
            x: 0,
            y: 0,
            w: 0.5,
            h: 1
        },
        {
            x: 0.5,
            y: 0,
            w: 0.5,
            h: 0.5
        },
        {
            x: 0.5,
            y: 0.5,
            w: 0.5,
            h: 0.5
        }
    ],
    halves: columnZones([0.5, 0.5]),
    thirds: columnZones([1 / 3, 1 / 3, 1 / 3]),
    sidebars: columnZones([0.25, 0.5, 0.25]),
    quarters: gridZones(2, 2),
    sixths: gridZones(3, 2)
};

var PRESET_IDS = ["kde", "halves", "thirds", "sidebars", "quarters", "sixths"];

var PRESET_NAMES = {
    kde: "Master and stack",
    halves: "Halves",
    thirds: "Thirds",
    sidebars: "Wide centre",
    quarters: "Quarters",
    sixths: "Six tiles"
};

var PRESET_ICONS = {
    kde: "dashboard",
    halves: "vertical_split",
    thirds: "view_column",
    sidebars: "view_week",
    quarters: "grid_view",
    sixths: "view_module",
    custom: "draw"
};

function presetName(id) {
    return PRESET_NAMES[id] ?? "Custom";
}

function presetIcon(id) {
    return PRESET_ICONS[id] ?? "grid_view";
}

function presetZones(id) {
    var zones = PRESETS[id] ?? PRESETS.kde;
    return sanitizeZones(zones);
}

function zonesForMonitor(monitors, name, defaultPreset) {
    var list = monitors ? Array.from(monitors) : [];
    for (var i = 0; i < list.length; i++) {
        var entry = list[i];
        if (!entry || entry.name !== name) continue;
        if (entry.preset === "custom") return sanitizeZones(entry.zones);
        return presetZones(entry.preset ?? defaultPreset);
    }
    return presetZones(defaultPreset);
}

function gapsForMonitor(monitors, name, fallback) {
    var list = monitors ? Array.from(monitors) : [];
    for (var i = 0; i < list.length; i++) {
        var entry = list[i];
        if (entry && entry.name === name && entry.gapsOverride) return normalizeGaps(entry.gapsOverride);
    }
    return normalizeGaps(fallback);
}
