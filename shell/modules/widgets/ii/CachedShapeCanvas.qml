import QtQuick
import "ShapeMorphCache.js" as ShapeMorphCache
import qs.modules.widgets.ii

Canvas {
    id: root
    property color color: "#685496"
    property var roundedPolygon: null
    property bool polygonIsNormalized: true
    property real borderWidth: 0
    property color borderColor: color
    property bool debug: false
    property real xOffset: 0
    property real yOffset: 0

    property var bounds: root.roundedPolygon ? root.roundedPolygon.calculateBounds() : [0, 0, 0, 0]
    implicitWidth: bounds[2] - bounds[0]
    implicitHeight: bounds[3] - bounds[1]

    property var prevRoundedPolygon: null
    property double progress: 1
    property var morphEntry: null
    readonly property var morph: root.morphEntry ? root.morphEntry.morph : null
    property Animation animation: NumberAnimation {
        duration: 350
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.42, 1.67, 0.21, 0.90, 1, 1]
    }

    onRoundedPolygonChanged: {
        const from = root.prevRoundedPolygon ?? root.roundedPolygon;
        root.morphEntry = ShapeMorphCache.entry(from, root.roundedPolygon);
        morphBehavior.enabled = false;
        if (from === root.roundedPolygon) {
            root.progress = 1;
            morphBehavior.enabled = true;
            root.requestPaint();
        } else {
            root.progress = 0;
            morphBehavior.enabled = true;
            root.progress = 1;
        }
        root.prevRoundedPolygon = root.roundedPolygon;
    }

    Behavior on progress {
        id: morphBehavior
        animation: root.animation
    }

    property bool paintMissed: false
    onWidthChanged: if (!visible) paintMissed = true
    onHeightChanged: if (!visible) paintMissed = true
    onVisibleChanged: {
        if (!visible || !paintMissed)
            return;
        paintMissed = false;
        requestPaint();
    }

    onProgressChanged: requestPaint()
    onColorChanged: requestPaint()
    onBorderWidthChanged: requestPaint()
    onBorderColorChanged: requestPaint()
    onDebugChanged: requestPaint()
    onXOffsetChanged: requestPaint()
    onYOffsetChanged: requestPaint()

    function traceMorph(ctx, match, t) {
        const u = 1 - t;
        const n = match.length;
        const first = match[0].a.points;
        const firstEnd = match[0].b.points;
        const startX = u * first[0] + t * firstEnd[0];
        const startY = u * first[1] + t * firstEnd[1];
        ctx.moveTo(startX, startY);
        for (let i = 0; i < n; i++) {
            const a = match[i].a.points;
            const b = match[i].b.points;
            const last = i === n - 1;
            ctx.bezierCurveTo(u * a[2] + t * b[2], u * a[3] + t * b[3], u * a[4] + t * b[4], u * a[5] + t * b[5],
                last ? startX : u * a[6] + t * b[6], last ? startY : u * a[7] + t * b[7]);
        }
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.fillStyle = root.color;
        ctx.clearRect(0, 0, width, height);
        if (!root.morph)
            return;
        const inPlace = root.progress !== 1 && !root.debug;
        const cubics = inPlace ? null : root.progress === 1
            ? ShapeMorphCache.settledCubics(root.morphEntry)
            : root.morph.asCubics(root.progress);
        if (inPlace ? root.morph.morphMatch.length === 0 : cubics.length === 0)
            return;
        const size = Math.min(root.width, root.height);

        ctx.save();
        if (root.polygonIsNormalized) {
            ctx.scale(size, size);
        }
        ctx.translate(root.xOffset, root.yOffset);

        ctx.beginPath();
        if (inPlace) {
            root.traceMorph(ctx, root.morph.morphMatch, root.progress);
        } else {
            ctx.moveTo(cubics[0].anchor0X, cubics[0].anchor0Y);
            for (const cubic of cubics) {
                ctx.bezierCurveTo(cubic.control0X, cubic.control0Y, cubic.control1X, cubic.control1Y, cubic.anchor1X, cubic.anchor1Y);
            }
        }
        ctx.closePath();
        ctx.fill();

        if (root.borderWidth > 0) {
            ctx.strokeStyle = root.borderColor;
            ctx.lineWidth = root.borderWidth;
            ctx.stroke();
        }

        if (root.debug) {
            const points = [];
            for (let i = 0; i < cubics.length; ++i) {
                const c = cubics[i];
                if (i === 0)
                    points.push({
                        x: c.anchor0X,
                        y: c.anchor0Y
                    });
                points.push({
                    x: c.anchor1X,
                    y: c.anchor1Y
                });
            }

            let radius = 2;

            ctx.fillStyle = "red";
            for (const p of points) {
                ctx.beginPath();
                ctx.arc(p.x, p.y, radius, 0, Math.PI * 2);
                ctx.fill();
            }
        }

        ctx.restore();
    }
}
