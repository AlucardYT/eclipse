.pragma library

var DESKTOP_TAB = "desktop";

var LOCKSCREEN_TAB = "lockscreen";

var AOD_TAB = "aod";

var TABS = [DESKTOP_TAB, LOCKSCREEN_TAB, AOD_TAB];

function tabIndex(tab) {
    const index = TABS.indexOf(tab);
    return index < 0 ? 0 : index;
}

function tabAt(index) {
    return TABS[index] || DESKTOP_TAB;
}

function resolveEscape(state) {
    const s = state || {};
    if (s.menuOpen || s.desktopMenuOpen)
        return "closeMenu";
    if (s.drawerOpen)
        return "closeDrawer";
    if (s.gestureInFlight)
        return "cancelGesture";
    if ((s.selectionCount || 0) > 0)
        return "clearSelection";
    if ((s.tab || DESKTOP_TAB) !== DESKTOP_TAB)
        return "desktopTab";
    return "exit";
}

var UNDO_LIMIT = 50;

function undoPush(stack, entry) {
    var next = listCopy(stack);
    next.push(entry);
    if (next.length > UNDO_LIMIT)
        next.shift();
    return next;
}

function undoPop(stack) {
    var next = listCopy(stack);
    if (next.length === 0)
        return { stack: next, entry: null };
    var entry = next.pop();
    return { stack: next, entry: entry };
}

function listCopy(list) {
    var out = [];
    var count = list && typeof list.length === "number" ? list.length : 0;
    for (var i = 0; i < count; i++)
        out.push(list[i]);
    return out;
}

var MIN_SCALE = 0.2;

var MAX_SCALE = 0.86;

function usableArea(input) {
    const screenWidth = (input && input.screenWidth) || 0;
    const screenHeight = (input && input.screenHeight) || 0;
    const top = (input && input.insetTop) || 0;
    const bottom = (input && input.insetBottom) || 0;
    const left = (input && input.insetLeft) || 0;
    const right = (input && input.insetRight) || 0;
    return {
        x: left,
        y: top,
        width: Math.max(0, screenWidth - left - right),
        height: Math.max(0, screenHeight - top - bottom)
    };
}

function viewportGeometry(input) {
    const screenWidth = (input && input.screenWidth) || 0;
    const screenHeight = (input && input.screenHeight) || 0;
    const drawerWidth = (input && input.drawerWidth) || 0;
    const margin = (input && input.margin) || 0;
    const edgeMargin = (input && input.edgeMargin !== undefined)
        ? input.edgeMargin : margin;
    const chromeThickness = (input && input.chromeThickness) || 0;
    if (screenWidth <= 0 || screenHeight <= 0)
        return {
            scale: 1, x: 0, y: 0, width: screenWidth, height: screenHeight,
            area: { x: 0, y: 0, width: screenWidth, height: screenHeight }
        };

    const area = usableArea(input);
    const bandTop = chromeThickness > 0
        ? edgeMargin + chromeThickness + margin : margin;
    const bandBottom = margin;
    const roomX = area.width - drawerWidth - margin * 2
        - (drawerWidth > 0 ? edgeMargin : 0);
    const roomY = area.height - bandTop - bandBottom;
    const scale = Math.max(MIN_SCALE,
        Math.min(MAX_SCALE, roomX / screenWidth, roomY / screenHeight));
    const width = screenWidth * scale;
    const height = screenHeight * scale;

    return {
        scale: scale,
        x: area.x + (area.width - width) / 2,
        y: area.y + bandTop + (roomY - height) / 2,
        width: width,
        height: height,
        area: area,
        drawer: drawerWidth,
        margin: margin,
        edgeMargin: edgeMargin
    };
}

function drawerTravel(geometry) {
    if (!geometry || !(geometry.width > 0) || !geometry.area)
        return 0;
    const free = (geometry.area.width - geometry.width) / 2;
    const edge = geometry.edgeMargin !== undefined
        ? geometry.edgeMargin : (geometry.margin || 0);
    return Math.max(0,
        (geometry.drawer || 0) + (geometry.margin || 0) + edge - free);
}

function chromeBandFraction(geometry) {
    if (!geometry)
        return 0.5;
    const margin = geometry.margin || 0;
    const edge = geometry.edgeMargin !== undefined ? geometry.edgeMargin : margin;
    const slack = edge + margin;
    return slack > 0 ? edge / slack : 0.5;
}

function atProgress(geometry, progress, drawerShift) {
    const t = Math.max(0, Math.min(1, progress || 0));
    return {
        scale: 1 + (geometry.scale - 1) * t,
        x: (geometry.x - (drawerShift || 0)) * t,
        y: geometry.y * t
    };
}

function cardRect(geometry, progress, screenWidth, screenHeight, drawerShift) {
    const applied = atProgress(geometry, progress, drawerShift);
    return {
        x: applied.x,
        y: applied.y,
        width: screenWidth * applied.scale,
        height: screenHeight * applied.scale
    };
}

function areaRect(geometry, progress, screenWidth, screenHeight) {
    const t = Math.max(0, Math.min(1, progress || 0));
    const area = geometry.area || { x: 0, y: 0, width: screenWidth, height: screenHeight };
    return {
        x: area.x * t,
        y: area.y * t,
        width: screenWidth + (area.width - screenWidth) * t,
        height: screenHeight + (area.height - screenHeight) * t
    };
}

function drawerRect(geometry, progress, drawerProgress, screenWidth, screenHeight) {
    const t = Math.max(0, Math.min(1, progress || 0));
    const p = Math.max(0, drawerProgress || 0) * t;
    const area = areaRect(geometry, progress, screenWidth, screenHeight);
    const card = cardRect(geometry, progress, screenWidth, screenHeight);
    const width = (geometry.drawer || 0) * p;
    const edge = geometry.edgeMargin !== undefined
        ? geometry.edgeMargin : (geometry.margin || 0);
    return {
        x: area.x + area.width - edge - width,
        y: card.y,
        width: width,
        height: card.height
    };
}

function pointInDrawerReveal(reveal, x, y) {
    if (!reveal)
        return false;
    const width = reveal.width || 0;
    const height = reveal.height || 0;
    if (!(width > 0) || !(height > 0))
        return false;
    return x >= reveal.x && x <= reveal.x + width
        && y >= reveal.y && y <= reveal.y + height;
}

function canvasPointFromScreen(geometry, progress, drawerShift, screenX, screenY) {
    const applied = atProgress(geometry, progress, drawerShift);
    if (!(applied.scale > 0))
        return { x: screenX, y: screenY };
    return {
        x: (screenX - applied.x) / applied.scale,
        y: (screenY - applied.y) / applied.scale
    };
}

function dropPosition(input) {
    const grid = (input && input.gridSize) || 12;
    const width = (input && input.widgetWidth) || 0;
    const height = (input && input.widgetHeight) || 0;
    const screenWidth = (input && input.screenWidth) || 0;
    const screenHeight = (input && input.screenHeight) || 0;
    const snap = value => Math.round(value / grid) * grid;
    const x = snap(((input && input.canvasX) || 0) - width / 2);
    const y = snap(((input && input.canvasY) || 0) - height / 2);
    return {
        x: Math.max(0, Math.min(screenWidth - Math.max(width, grid), x)),
        y: Math.max(0, Math.min(screenHeight - Math.max(height, grid), y))
    };
}

var SIZE_STEPS = [0.5, 0.75, 1, 1.25, 1.5, 2];

function steppedScale(current, direction) {
    var steps = SIZE_STEPS;
    var nearest = 0;
    for (var i = 1; i < steps.length; i++) {
        if (Math.abs(steps[i] - current) < Math.abs(steps[nearest] - current))
            nearest = i;
    }
    var next = nearest + (direction < 0 ? -1 : 1);
    if (next < 0 || next >= steps.length)
        return null;
    return steps[next];
}

function nearestSizeStep(current) {
    var steps = SIZE_STEPS;
    var nearest = steps[0];
    for (var i = 1; i < steps.length; i++) {
        if (Math.abs(steps[i] - current) < Math.abs(nearest - current))
            nearest = steps[i];
    }
    return nearest;
}

function barDropTarget(slots, anchors, point, axis) {
    if (!point) return null;
    var best = null;
    var bestDistance = Infinity;
    var seen = [false, false, false];
    var list = slots || [];
    for (var i = 0; i < list.length; i++) {
        var slot = list[i];
        if (!slot || !slot.centre) continue;
        seen[slot.bucket] = true;
        var distance = Math.abs(point[axis] - slot.centre[axis]);
        if (distance < bestDistance) {
            bestDistance = distance;
            best = { bucket: slot.bucket, index: slot.index + (point[axis] > slot.centre[axis] ? 1 : 0) };
        }
    }
    var stand = anchors || [];
    for (var b = 0; b < 3; b++) {
        if (seen[b] || !stand[b]) continue;
        var anchorDistance = Math.abs(point[axis] - stand[b][axis]);
        if (anchorDistance < bestDistance) {
            bestDistance = anchorDistance;
            best = { bucket: b, index: 0 };
        }
    }
    return best;
}

function moveTargetForInsertion(from, insertion) {
    return insertion > from ? insertion - 1 : insertion;
}

function createBarDragState() {
    return { "chosen": null, "pending": null, "since": 0, "anchor": 0 };
}

function buildBarGapCells(groups, empties) {
    const cells = [];
    const gs = groups || [];
    for (let g = 0; g < gs.length; g++) {
        const bucket = gs[g].bucket;
        const list = (gs[g].slots || []).slice().sort((a, b) => a.at - b.at);
        if (list.length === 0)
            continue;
        for (let i = 0; i < list.length; i++) {
            const s = list[i];
            const prev = i > 0 ? list[i - 1] : null;
            const beforeAt = prev !== null
                ? (prev.at + s.at) / 2
                : s.at - Math.max(24, s.extent / 2 + 4);
            cells.push({ "key": "b" + bucket + ":" + s.index, "bucket": bucket, "index": s.index, "at": beforeAt });
        }
        const last = list[list.length - 1];
        cells.push({
            "key": "b" + bucket + ":" + (last.index + 1),
            "bucket": bucket,
            "index": last.index + 1,
            "at": last.at + Math.max(24, last.extent / 2 + 4),
        });
    }
    const es = empties || [];
    for (let e = 0; e < es.length; e++) {
        if (es[e] && Number.isFinite(Number(es[e].at)))
            cells.push({ "key": "e" + es[e].bucket, "bucket": es[e].bucket, "index": 0, "at": Number(es[e].at) });
    }
    cells.sort((a, b) => a.at - b.at);
    return cells;
}

function resolveBarGap(cells, pointer, state, options) {
    const list = cells || [];
    if (list.length === 0)
        return null;
    const position = Number(pointer);
    if (!isFinite(position))
        return null;
    const config = options || {};
    const now = Number(config.now) || 0;
    const hysteresis = Math.max(0, Math.min(0.49, Number(config.hysteresis) || 0.25));
    const settleMs = Math.max(0, Number(config.settleMs) || 0);

    let nearest = list[0];
    let nearestDistance = Math.abs(position - list[0].at);
    for (let i = 1; i < list.length; i++) {
        const distance = Math.abs(position - list[i].at);
        if (distance < nearestDistance) {
            nearestDistance = distance;
            nearest = list[i];
        }
    }

    if (!state)
        return { "cell": nearest, "changed": true };
    if (state.chosen === null) {
        state.chosen = nearest;
        state.since = now;
        state.anchor = position;
        return { "cell": nearest, "changed": true };
    }

    const chosen = state.chosen;
    if (chosen.key === nearest.key) {
        state.pending = null;
        return { "cell": chosen, "changed": false };
    }

    const step = nearest.at - chosen.at;
    const distance = Math.abs(step);
    const boundary = (chosen.at + nearest.at) / 2 + (step > 0 ? 1 : -1) * distance * hysteresis;
    const crossed = step > 0 ? position >= boundary : position <= boundary;
    if (!crossed) {
        return { "cell": chosen, "changed": false };
    }
    if (settleMs > 0 && now - state.since < settleMs
        && Math.abs(position - state.anchor) < distance) {
        state.pending = nearest;
        return { "cell": chosen, "changed": false };
    }

    state.chosen = nearest;
    state.pending = null;
    state.since = now;
    state.anchor = position;
    return { "cell": nearest, "changed": true };
}

function flushBarGap(state) {
    if (!state || !state.pending)
        return false;
    state.chosen = state.pending;
    state.pending = null;
    return true;
}
