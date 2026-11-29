.pragma library

var MODES = [
    "left", "hcenter", "right",
    "top", "vcenter", "bottom",
    "hdistribute", "vdistribute"
];

function isHorizontal(mode) {
    return mode === "left" || mode === "hcenter" || mode === "right" || mode === "hdistribute";
}

function isDistribute(mode) {
    return mode === "hdistribute" || mode === "vdistribute";
}

function minimumMembers(mode) {
    return isDistribute(mode) ? 3 : 2;
}

function bounds(members) {
    var list = asList(members);
    if (list.length === 0) return null;
    var minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    for (var i = 0; i < list.length; i++) {
        var box = list[i].box;
        if (!box) continue;
        minX = Math.min(minX, box.x);
        minY = Math.min(minY, box.y);
        maxX = Math.max(maxX, box.x + box.width);
        maxY = Math.max(maxY, box.y + box.height);
    }
    if (!isFinite(minX)) return null;
    return { x: minX, y: minY, width: maxX - minX, height: maxY - minY };
}

function wantedStarts(members, mode) {
    var list = asList(members);
    var frame = bounds(list);
    if (frame === null) return {};
    var horizontal = isHorizontal(mode);
    var out = {};

    if (!isDistribute(mode)) {
        for (var i = 0; i < list.length; i++) {
            var box = list[i].box;
            if (!box) continue;
            if (mode === "left") out[list[i].id] = frame.x;
            else if (mode === "right") out[list[i].id] = frame.x + frame.width - box.width;
            else if (mode === "hcenter") out[list[i].id] = frame.x + (frame.width - box.width) / 2;
            else if (mode === "top") out[list[i].id] = frame.y;
            else if (mode === "bottom") out[list[i].id] = frame.y + frame.height - box.height;
            else if (mode === "vcenter") out[list[i].id] = frame.y + (frame.height - box.height) / 2;
        }
        return out;
    }

    var ordered = sortedAlong(list, horizontal);
    if (ordered.length < 3) return {};
    var span = horizontal ? frame.width : frame.height;
    var occupied = 0;
    for (var j = 0; j < ordered.length; j++)
        occupied += horizontal ? ordered[j].box.width : ordered[j].box.height;
    var gap = (span - occupied) / (ordered.length - 1);
    var cursor = horizontal ? frame.x : frame.y;
    for (var k = 0; k < ordered.length; k++) {
        out[ordered[k].id] = cursor;
        cursor += (horizontal ? ordered[k].box.width : ordered[k].box.height) + gap;
    }
    return out;
}

function deltas(members, mode) {
    var list = asList(members);
    if (MODES.indexOf(mode) === -1) return {};
    if (list.length < minimumMembers(mode)) return {};
    var wanted = wantedStarts(list, mode);
    var horizontal = isHorizontal(mode);
    var out = {};
    for (var i = 0; i < list.length; i++) {
        var member = list[i];
        if (!member.box || !(member.id in wanted)) continue;
        var from = horizontal ? member.box.x : member.box.y;
        var delta = wanted[member.id] - from;
        var low = horizontal ? member.minX : member.minY;
        var high = horizontal ? member.maxX : member.maxY;
        var stored = horizontal ? member.x : member.y;
        delta = clampDelta(delta, stored, low, high);
        if (Math.abs(delta) < 0.5) continue;
        out[member.id] = horizontal ? { dx: delta, dy: 0 } : { dx: 0, dy: delta };
    }
    return out;
}

function clampDelta(delta, stored, minimum, maximum) {
    if (delta === 0) return 0;
    var low = isNumber(minimum) ? minimum : -Infinity;
    var high = isNumber(maximum) ? maximum : Infinity;
    var target = Math.max(low, Math.min(high, stored + delta));
    return target - stored;
}

function sortedAlong(list, horizontal) {
    var out = [];
    for (var i = 0; i < list.length; i++)
        if (list[i].box) out.push(list[i]);
    out.sort(function (a, b) {
        return horizontal ? (a.box.x - b.box.x) : (a.box.y - b.box.y);
    });
    return out;
}

function isNumber(value) {
    return typeof value === "number" && isFinite(value);
}

function asList(value) {
    if (value === null || value === undefined) return [];
    if (typeof value.length !== "number") return [];
    var out = [];
    for (var index = 0; index < value.length; index++) {
        if (value[index]) out.push(value[index]);
    }
    return out;
}
