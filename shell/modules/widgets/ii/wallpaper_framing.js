.pragma library

var ZOOM_MIN = 1.0;
var ZOOM_MAX = 4.0;
var EPSILON = 0.0005;

function defaults() {
    return { "zoom": 1, "x": 0, "y": 0, "rotation": 0, "flipH": false, "flipV": false, "centered": false };
}

function clamp(value, lo, hi) {
    return Math.max(lo, Math.min(hi, value));
}

function finite(value, fallback) {
    const n = Number(value);
    return isFinite(n) ? n : fallback;
}

function snapRotation(value) {
    const quarters = Math.round(finite(value, 0) / 90);
    return ((quarters % 4) + 4) % 4 * 90;
}

function normalize(raw) {
    const source = raw ?? {};
    return {
        "zoom": clamp(finite(source.zoom, 1), ZOOM_MIN, ZOOM_MAX),
        "x": clamp(finite(source.x, 0), -1, 1),
        "y": clamp(finite(source.y, 0), -1, 1),
        "rotation": snapRotation(source.rotation),
        "flipH": source.flipH === true,
        "flipV": source.flipV === true,
        "centered": source.centered === true
    };
}

function isIdentity(raw) {
    const f = normalize(raw);
    return Math.abs(f.zoom - 1) < EPSILON
        && Math.abs(f.x) < EPSILON
        && Math.abs(f.y) < EPSILON
        && f.rotation === 0
        && !f.flipH
        && !f.flipV
        && !f.centered;
}

function equal(a, b) {
    const p = normalize(a);
    const q = normalize(b);
    return Math.abs(p.zoom - q.zoom) < EPSILON
        && Math.abs(p.x - q.x) < EPSILON
        && Math.abs(p.y - q.y) < EPSILON
        && p.rotation === q.rotation
        && p.flipH === q.flipH
        && p.flipV === q.flipV
        && p.centered === q.centered;
}

function isSideways(rotation) {
    return snapRotation(rotation) % 180 !== 0;
}

function rotatedBounds(width, height, angle) {
    const radians = angle * Math.PI / 180;
    const c = Math.abs(Math.cos(radians));
    const s = Math.abs(Math.sin(radians));
    return { "width": width * c + height * s, "height": width * s + height * c };
}

function coverCorrection(planeWidth, planeHeight, width, height, angle, cx, cy) {
    if (!(width > 0) || !(height > 0))
        return 1;
    const radians = angle * Math.PI / 180;
    const c = Math.cos(radians);
    const s = Math.sin(radians);
    let k = 1;
    for (const sx of [-1, 1]) {
        for (const sy of [-1, 1]) {
            const px = sx * planeWidth / 2 - cx;
            const py = sy * planeHeight / 2 - cy;
            const u = px * c + py * s;
            const v = -px * s + py * c;
            k = Math.max(k, 2 * Math.abs(u) / width, 2 * Math.abs(v) / height);
        }
    }
    return k - 1 < 1e-9 ? 1 : k;
}

function layout(planeWidth, planeHeight, imageWidth, imageHeight, raw, angle, centering) {
    const f = normalize(raw);
    const turn = angle === undefined || angle === null ? f.rotation : finite(angle, f.rotation);
    const result = {
        "width": planeWidth,
        "height": planeHeight,
        "x": 0,
        "y": 0,
        "angle": 0,
        "scaleX": 1,
        "scaleY": 1,
        "rangeX": 0,
        "rangeY": 0,
        "scale": 1
    };
    if (!(planeWidth > 0) || !(planeHeight > 0) || !(imageWidth > 0) || !(imageHeight > 0))
        return result;

    const bounds = rotatedBounds(imageWidth, imageHeight, turn);
    const cover = Math.max(planeWidth / bounds.width, planeHeight / bounds.height);
    const t = centering === undefined || centering === null ? (f.centered ? 1 : 0) : clamp(finite(centering, 0), 0, 1);
    const own = Math.min(1, Math.min(planeWidth / bounds.width, planeHeight / bounds.height));
    let scale = (cover + (own - cover) * t) * f.zoom;
    const rangeX = Math.max(0, (bounds.width * scale - planeWidth) / 2);
    const rangeY = Math.max(0, (bounds.height * scale - planeHeight) / 2);
    const cx = -f.x * rangeX;
    const cy = -f.y * rangeY;
    if (t === 0)
        scale *= coverCorrection(planeWidth, planeHeight, imageWidth * scale, imageHeight * scale, turn, cx, cy);

    result.width = imageWidth * scale;
    result.height = imageHeight * scale;
    result.x = cx;
    result.y = cy;
    result.angle = turn;
    result.scaleX = f.flipH ? -1 : 1;
    result.scaleY = f.flipV ? -1 : 1;
    result.rangeX = rangeX;
    result.rangeY = rangeY;
    result.scale = scale;
    return result;
}

function snapAxis(value, range, threshold, targets) {
    let best = -1;
    let bestDistance = Infinity;
    const centre = -value * range;
    for (let i = 0; i < targets.length; i++) {
        const target = finite(targets[i], NaN);
        if (!isFinite(target) || Math.abs(target) > range + EPSILON)
            continue;
        const distance = Math.abs(centre - target);
        if (distance <= threshold && distance < bestDistance) {
            best = i;
            bestDistance = distance;
        }
    }
    if (best < 0)
        return { "value": value, "index": -1 };
    return { "value": clamp(-targets[best] / range, -1, 1), "index": best };
}

function panTo(start, dx, dy, rangeX, rangeY, snap, targets) {
    const f = normalize(start);
    const threshold = Math.max(0, finite(snap, 0));
    const targetsX = Array.isArray(targets?.x) ? targets.x : [0];
    const targetsY = Array.isArray(targets?.y) ? targets.y : [0];
    let x = f.x;
    let y = f.y;
    let snapIndexX = -1;
    let snapIndexY = -1;
    if (rangeX > EPSILON) {
        x = clamp(f.x - dx / rangeX, -1, 1);
        if (threshold > 0) {
            const hit = snapAxis(x, rangeX, threshold, targetsX);
            x = hit.value;
            snapIndexX = hit.index;
        }
    }
    if (rangeY > EPSILON) {
        y = clamp(f.y - dy / rangeY, -1, 1);
        if (threshold > 0) {
            const hit = snapAxis(y, rangeY, threshold, targetsY);
            y = hit.value;
            snapIndexY = hit.index;
        }
    }
    return {
        "x": x,
        "y": y,
        "snappedX": snapIndexX >= 0,
        "snappedY": snapIndexY >= 0,
        "snapIndexX": snapIndexX,
        "snapIndexY": snapIndexY,
        "atLeft": rangeX > EPSILON && x <= -1 + EPSILON,
        "atRight": rangeX > EPSILON && x >= 1 - EPSILON,
        "atTop": rangeY > EPSILON && y <= -1 + EPSILON,
        "atBottom": rangeY > EPSILON && y >= 1 - EPSILON
    };
}

function pointOffset(frame, u, v) {
    const px = (finite(u, 0.5) - 0.5) * frame.width;
    const py = (finite(v, 0.5) - 0.5) * frame.height;
    const radians = finite(frame.angle, 0) * Math.PI / 180;
    const c = Math.cos(radians);
    const s = Math.sin(radians);
    return {
        "x": (px * c - py * s) * (frame.scaleX < 0 ? -1 : 1),
        "y": (px * s + py * c) * (frame.scaleY < 0 ? -1 : 1)
    };
}

function zoomAt(planeWidth, planeHeight, imageWidth, imageHeight, raw, zoom, px, py) {
    const f = normalize(raw);
    const nextZoom = clamp(finite(zoom, f.zoom), ZOOM_MIN, ZOOM_MAX);
    const before = layout(planeWidth, planeHeight, imageWidth, imageHeight, f);
    const centred = Object.assign({}, f, { "zoom": nextZoom, "x": 0, "y": 0 });
    const after = layout(planeWidth, planeHeight, imageWidth, imageHeight, centred);
    const next = Object.assign({}, f, { "zoom": nextZoom });
    if (!(before.scale > 0) || !(after.scale > 0))
        return next;
    const ratio = after.scale / before.scale;
    const pointerX = finite(px, 0);
    const pointerY = finite(py, 0);
    const cx = pointerX - (pointerX - before.x) * ratio;
    const cy = pointerY - (pointerY - before.y) * ratio;
    next.x = after.rangeX > EPSILON ? clamp(-cx / after.rangeX, -1, 1) : 0;
    next.y = after.rangeY > EPSILON ? clamp(-cy / after.rangeY, -1, 1) : 0;
    return next;
}

function rotateBy(planeWidth, planeHeight, imageWidth, imageHeight, raw, turns) {
    const f = normalize(raw);
    const step = Math.round(finite(turns, 0));
    const next = Object.assign({}, f, { "rotation": snapRotation(f.rotation + step * 90) });
    if (step === 0)
        return next;
    const before = layout(planeWidth, planeHeight, imageWidth, imageHeight, f);
    const after = layout(planeWidth, planeHeight, imageWidth, imageHeight,
        Object.assign({}, next, { "x": 0, "y": 0 }));
    const quarter = ((step % 4) + 4) % 4;
    let cx = before.x;
    let cy = before.y;
    for (let i = 0; i < quarter; i++) {
        const turned = -cy;
        cy = cx;
        cx = turned;
    }
    next.x = after.rangeX > EPSILON ? clamp(-cx / after.rangeX, -1, 1) : 0;
    next.y = after.rangeY > EPSILON ? clamp(-cy / after.rangeY, -1, 1) : 0;
    return next;
}

function flip(raw, axis) {
    const f = normalize(raw);
    if (axis === "horizontal")
        return Object.assign({}, f, { "flipH": !f.flipH, "x": f.x === 0 ? 0 : -f.x });
    if (axis === "vertical")
        return Object.assign({}, f, { "flipV": !f.flipV, "y": f.y === 0 ? 0 : -f.y });
    return f;
}

function animationTarget(fromAngle, toRotation) {
    const from = finite(fromAngle, 0);
    const to = snapRotation(toRotation);
    let delta = ((to - from) % 360 + 540) % 360 - 180;
    return from + delta;
}
