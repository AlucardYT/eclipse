.pragma library

function distance(angleDeg, half, radius) {
    const a = angleDeg * Math.PI / 180;
    const dx = Math.sin(a);
    const dy = -Math.cos(a);
    const r = Math.max(0, Math.min(radius, half));
    const t = half / Math.max(Math.abs(dx), Math.abs(dy));
    const px = dx * t;
    const py = dy * t;
    const inner = half - r;
    if (Math.abs(px) <= inner || Math.abs(py) <= inner)
        return t;
    const cx = Math.sign(px) * inner;
    const cy = Math.sign(py) * inner;
    const dot = dx * cx + dy * cy;
    const disc = dot * dot - (cx * cx + cy * cy) + r * r;
    return dot + Math.sqrt(Math.max(0, disc));
}

function point(angleDeg, half, radius, centre) {
    const d = distance(angleDeg, half, radius);
    const a = angleDeg * Math.PI / 180;
    return Qt.point(centre + Math.sin(a) * d, centre - Math.cos(a) * d);
}
