import QtQuick

import qs.services
import qs.modules.widgets.ii

Item {
    id: root

    property int wCode: (Weather.data && Weather.data.wCode !== undefined) ? Weather.data.wCode : 113
    property bool isNight: {
        if (DateTime.clock && DateTime.clock.date) {
            const hour = DateTime.clock.date.getHours();
            return hour >= 18 || hour < 6;
        }
        return false;
    }
    property color dotColor: WidgetColorScheme.textColorOnBg
    property real iconSize: Math.min(width, height)

    function getDotMatrix() {
        const code = root.wCode;
        const night = root.isNight;
        if (code === 113)
            return night ? getMoonDots() : getSunDots();
        else if (code === 116)
            return night ? getCloudMoonDots() : getCloudSunDots();
        else if (code === 143 || code === 248)
            return getFogDots();
        else if (code === 176 || code === 266 || code === 296 || code === 302 || code === 308 || code === 353)
            return getRainDots();
        else if (code === 200 || code === 386 || code === 389)
            return getThunderDots();
        else if (code === 284 || code === 311 || code === 326 || code === 332 || code === 338 || code === 368)
            return getSnowDots();
        return getCloudDots();
    }

    function getCloudDots() {

        const dots = [];
        const cols = [[1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5], [0, 1, 2, 3], [0, 1, 2, 3, 4], [0, 1, 2, 3, 4, 5, 6, 7], [0, 1, 2, 3, 4, 5, 6, 7], [0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4], [0, 1, 2], [0, 1]];
        for (let x = 0; x < cols.length; x++) {
            const rows = cols[x];
            for (let r = 0; r < rows.length; r++) {
                dots.push({
                    "x": x,
                    "y": rows[r]
                });
            }
        }
        return dots;
    }

    function getSunDots() {
        const dots = [];
        for (let x = 3; x <= 5; x++) {
            for (let y = 3; y <= 5; y++) {
                dots.push({
                    "x": x,
                    "y": y
                });
            }
        }
        dots.push({
            "x": 4,
            "y": 7
        });
        dots.push({
            "x": 4,
            "y": 1
        });
        dots.push({
            "x": 1,
            "y": 4
        });
        dots.push({
            "x": 7,
            "y": 4
        });
        dots.push({
            "x": 2,
            "y": 6
        });
        dots.push({
            "x": 6,
            "y": 6
        });
        dots.push({
            "x": 2,
            "y": 2
        });
        dots.push({
            "x": 6,
            "y": 2
        });
        return dots;
    }

    function getMoonDots() {
        const dots = [];
        const moonRows = [{
            "y": 7,
            "xs": [2, 3]
        }, {
            "y": 6,
            "xs": [1, 2, 3]
        }, {
            "y": 5,
            "xs": [0, 1, 2]
        }, {
            "y": 4,
            "xs": [0, 1, 2]
        }, {
            "y": 3,
            "xs": [0, 1, 2]
        }, {
            "y": 2,
            "xs": [1, 2, 3]
        }, {
            "y": 1,
            "xs": [2, 3, 4]
        }, {
            "y": 0,
            "xs": [3, 4]
        }];
        for (let i = 0; i < moonRows.length; i++) {
            const row = moonRows[i];
            for (let j = 0; j < row.xs.length; j++) {
                dots.push({
                    "x": row.xs[j],
                    "y": row.y
                });
            }
        }
        dots.push({
            "x": 7,
            "y": 7
        });
        dots.push({
            "x": 7,
            "y": 5
        });
        dots.push({
            "x": 6,
            "y": 6
        });
        dots.push({
            "x": 8,
            "y": 6
        });
        return dots;
    }

    function getCloudSunDots() {

        const dots = [];
        dots.push({
            "x": 1,
            "y": 5
        });
        dots.push({
            "x": 2,
            "y": 7
        });
        dots.push({
            "x": 4,
            "y": 8
        });
        dots.push({
            "x": 6,
            "y": 7
        });
        dots.push({
            "x": 7,
            "y": 5
        });
        const cols = [[], [1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4], [0, 1, 2, 3, 4], [0, 1, 2, 3], [0, 1, 2, 3, 4], [0, 1, 2, 3, 4], [0, 1, 2, 3], [0, 1, 2], [1]];
        for (let x = 0; x < cols.length; x++) {
            const rows = cols[x];
            for (let r = 0; r < rows.length; r++) {
                dots.push({
                    "x": x,
                    "y": rows[r]
                });
            }
        }
        return dots;
    }

    function getCloudMoonDots() {

        const dots = [];
        const moonCoords = [{
            "x": 7,
            "y": 8
        }, {
            "x": 8,
            "y": 8
        }, {
            "x": 6,
            "y": 7
        }, {
            "x": 7,
            "y": 7
        }, {
            "x": 6,
            "y": 6
        }, {
            "x": 7,
            "y": 6
        }, {
            "x": 7,
            "y": 5
        }, {
            "x": 8,
            "y": 5
        }];
        for (let i = 0; i < moonCoords.length; i++) {
            dots.push(moonCoords[i]);
        }
        dots.push({
            "x": 10,
            "y": 8
        });
        const cols = [[], [1, 2], [0, 1, 2, 3], [0, 1, 2, 3, 4], [0, 1, 2, 3, 4], [0, 1, 2, 3], [0, 1, 2, 3, 4], [0, 1, 2, 3], [0, 1, 2], [1]];
        for (let x = 0; x < cols.length; x++) {
            const rows = cols[x];
            for (let r = 0; r < rows.length; r++) {
                dots.push({
                    "x": x,
                    "y": rows[r]
                });
            }
        }
        return dots;
    }

    function getRainDots() {
        const dots = [];
        const cloudDots = getCloudDots();
        for (let i = 0; i < cloudDots.length; i++) {
            dots.push({
                "x": cloudDots[i].x,
                "y": cloudDots[i].y + 3
            });
        }
        dots.push({
            "x": 2,
            "y": 1
        }, {
            "x": 3,
            "y": 0
        });
        dots.push({
            "x": 5,
            "y": 1
        }, {
            "x": 6,
            "y": 0
        });
        dots.push({
            "x": 8,
            "y": 1
        }, {
            "x": 9,
            "y": 0
        });
        return dots;
    }

    function getThunderDots() {
        const dots = [];
        const cloudDots = getCloudDots();
        for (let i = 0; i < cloudDots.length; i++) {
            dots.push({
                "x": cloudDots[i].x,
                "y": cloudDots[i].y + 4
            });
        }
        dots.push({
            "x": 6,
            "y": 4
        }, {
            "x": 5,
            "y": 3
        }, {
            "x": 4,
            "y": 2
        }, {
            "x": 5,
            "y": 2
        }, {
            "x": 4,
            "y": 1
        }, {
            "x": 3,
            "y": 0
        });
        return dots;
    }

    function getSnowDots() {
        const dots = [];
        const cloudDots = getCloudDots();
        for (let i = 0; i < cloudDots.length; i++) {
            dots.push({
                "x": cloudDots[i].x,
                "y": cloudDots[i].y + 3
            });
        }
        dots.push({
            "x": 2,
            "y": 1
        }, {
            "x": 4,
            "y": 0
        }, {
            "x": 6,
            "y": 1
        }, {
            "x": 8,
            "y": 0
        }, {
            "x": 10,
            "y": 1
        });
        return dots;
    }

    function getFogDots() {
        const dots = [];
        for (let x = 2; x <= 9; x++) dots.push({
            "x": x,
            "y": 5
        })
        for (let x = 1; x <= 10; x++) dots.push({
            "x": x,
            "y": 3
        })
        for (let x = 2; x <= 9; x++) dots.push({
            "x": x,
            "y": 1
        })
        return dots;
    }

    implicitWidth: 120
    implicitHeight: 120
    onWCodeChanged: canvas.requestPaint()
    onIsNightChanged: canvas.requestPaint()
    onDotColorChanged: canvas.requestPaint()
    onIconSizeChanged: canvas.requestPaint()

    Canvas {
        id: canvas

        anchors.fill: parent
        renderTarget: Canvas.Image
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            const dots = root.getDotMatrix();
            if (!dots || dots.length === 0)
                return ;

            let minX = Infinity, maxX = -Infinity;
            let minY = Infinity, maxY = -Infinity;
            for (let i = 0; i < dots.length; i++) {
                const pt = dots[i];
                if (pt.x < minX)
                    minX = pt.x;

                if (pt.x > maxX)
                    maxX = pt.x;

                if (pt.y < minY)
                    minY = pt.y;

                if (pt.y > maxY)
                    maxY = pt.y;

            }
            const gridW = maxX - minX + 1;
            const gridH = maxY - minY + 1;
            const maxSpan = Math.max(gridW, gridH, 1);
            const padding = 14;
            const availSize = Math.max(10, root.iconSize - padding * 2);
            const spacing = availSize / maxSpan;
            const dotRadius = Math.max(1.5, spacing * 0.4);
            const centerX = canvas.width / 2;
            const centerY = canvas.height / 2;
            const midGridX = (minX + maxX) / 2;
            const midGridY = (minY + maxY) / 2;
            ctx.fillStyle = root.dotColor.toString();
            for (let i = 0; i < dots.length; i++) {
                const pt = dots[i];
                const px = centerX + (pt.x - midGridX) * spacing;
                const py = centerY - (pt.y - midGridY) * spacing;
                ctx.beginPath();
                ctx.arc(px, py, dotRadius, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }

}
