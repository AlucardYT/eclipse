.pragma library

function direction(key, keys) {
    const k = keys || {};
    if (key === k.left) return { dx: -1, dy: 0 };
    if (key === k.right) return { dx: 1, dy: 0 };
    if (key === k.up) return { dx: 0, dy: -1 };
    if (key === k.down) return { dx: 0, dy: 1 };
    return null;
}

function step(current, delta, lattice, origin) {
    const cell = positive(lattice);
    if (cell === 0) return current + delta;
    const base = origin || 0;
    return Math.round((current + delta - base) / cell) * cell + base;
}

function groupDelta(members, dx, dy) {
    const list = asList(members);
    if (list.length === 0) return { dx: 0, dy: 0 };
    let allowedX = dx;
    let allowedY = dy;
    for (const member of list) {
        allowedX = shrink(allowedX, member.x, member.minX, member.maxX);
        allowedY = shrink(allowedY, member.y, member.minY, member.maxY);
    }
    return { dx: allowedX, dy: allowedY };
}

function shrink(delta, value, minimum, maximum) {
    if (delta === 0) return 0;
    const low = isNumber(minimum) ? minimum : -Infinity;
    const high = isNumber(maximum) ? maximum : Infinity;
    if (delta > 0) return Math.max(0, Math.min(delta, high - value));
    return Math.min(0, Math.max(delta, low - value));
}

function isNumber(value) {
    return typeof value === "number" && isFinite(value);
}

function positive(value) {
    return isNumber(value) && value > 0 ? value : 0;
}

function asList(value) {
    if (value === null || value === undefined) return [];
    if (typeof value.length !== "number") return [];
    const out = [];
    for (let index = 0; index < value.length; index++) {
        if (value[index]) out.push(value[index]);
    }
    return out;
}
