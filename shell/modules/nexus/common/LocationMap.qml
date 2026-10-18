pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

// Mapa simples de tiles (Esri Canvas, sem chave) para escolher um ponto: arrastar move, roda/botões
// mudam o zoom, clique escolhe. Sem QtLocation: só Image de tiles 256px em Web Mercator.
ConnectedRect {
    id: root

    property real centerLat: -23.55
    property real centerLon: -46.63
    property int zoom: 10
    // ponto marcado (NaN = nenhum)
    property real pinLat: NaN
    property real pinLon: NaN

    signal picked(lat: real, lon: real)

    readonly property int tileSize: 256
    readonly property int worldTiles: Math.pow(2, zoom)
    readonly property real cx: lonToX(centerLon)
    readonly property real cy: latToY(centerLat)
    readonly property string tileBase: `https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_${Colours.light ? "Light" : "Dark"}_Gray`

    readonly property var tiles: {
        const out = [];
        const x0 = Math.floor((cx - width / 2) / tileSize);
        const x1 = Math.floor((cx + width / 2) / tileSize);
        const y0 = Math.max(0, Math.floor((cy - height / 2) / tileSize));
        const y1 = Math.min(worldTiles - 1, Math.floor((cy + height / 2) / tileSize));
        for (let ty = y0; ty <= y1; ty++)
            for (let tx = x0; tx <= x1; tx++)
                out.push({
                    tx,
                    ty,
                    px: tx * tileSize - cx + width / 2,
                    py: ty * tileSize - cy + height / 2
                });
        return out;
    }

    function lonToX(lon: real): real {
        return (lon + 180) / 360 * worldTiles * tileSize;
    }

    function latToY(lat: real): real {
        const r = Math.max(-85.0511, Math.min(85.0511, lat)) * Math.PI / 180;
        return (1 - Math.log(Math.tan(r) + 1 / Math.cos(r)) / Math.PI) / 2 * worldTiles * tileSize;
    }

    function xToLon(x: real): real {
        let lon = x / (worldTiles * tileSize) * 360 - 180;
        return ((lon + 540) % 360) - 180;
    }

    function yToLat(y: real): real {
        const n = Math.PI - 2 * Math.PI * y / (worldTiles * tileSize);
        return 180 / Math.PI * Math.atan(Math.sinh(n));
    }

    function setZoom(z: int): void {
        zoom = Math.max(2, Math.min(17, z));
    }

    implicitHeight: 260
    clip: true
    color: Colours.tPalette.m3surfaceContainerHigh

    Item {
        id: tileLayer

        anchors.fill: parent

        Repeater {
            model: root.tiles

            Image {
                id: tile

                required property var modelData

                readonly property string path: `MapServer/tile/${root.zoom}/${modelData.ty}/${((modelData.tx % root.worldTiles) + root.worldTiles) % root.worldTiles}`

                x: modelData.px
                y: modelData.py
                width: root.tileSize
                height: root.tileSize
                asynchronous: true
                cache: true
                source: `${root.tileBase}_Base/${path}`

                // nomes de cidades/ruas por cima
                Image {
                    anchors.fill: parent
                    asynchronous: true
                    cache: true
                    source: `${root.tileBase}_Reference/${tile.path}`
                }
            }
        }
    }

    // Pino no ponto escolhido
    MaterialIcon {
        visible: !isNaN(root.pinLat)
        x: root.lonToX(root.pinLon) - root.cx + root.width / 2 - width / 2
        y: root.latToY(root.pinLat) - root.cy + root.height / 2 - height + 4
        text: "location_on"
        fill: 1
        color: Colours.palette.m3primary
        fontStyle: Tokens.font.icon.extraLarge
        style: Text.Outline
        styleColor: Colours.palette.m3surface
    }

    DragHandler {
        id: drag

        property real startLat
        property real startLon

        target: null
        onActiveChanged: {
            if (active) {
                startLat = root.centerLat;
                startLon = root.centerLon;
            }
        }
        onTranslationChanged: {
            if (!active)
                return;
            root.centerLon = root.xToLon(root.lonToX(startLon) - translation.x);
            root.centerLat = root.yToLat(root.latToY(startLat) - translation.y);
        }
    }

    TapHandler {
        onTapped: point => {
            const lat = root.yToLat(root.cy - root.height / 2 + point.position.y);
            const lon = root.xToLon(root.cx - root.width / 2 + point.position.x);
            root.picked(lat, lon);
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.setZoom(root.zoom + (event.angleDelta.y > 0 ? 1 : -1))
    }

    Column {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.medium
        spacing: Tokens.spacing.extraSmall

        IconButton {
            icon: "add"
            type: IconButton.Tonal
            onClicked: root.setZoom(root.zoom + 1)
        }

        IconButton {
            icon: "remove"
            type: IconButton.Tonal
            onClicked: root.setZoom(root.zoom - 1)
        }
    }

    StyledText {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Tokens.padding.small
        text: "© Esri, HERE, Garmin, © OpenStreetMap"
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.label.small
        opacity: 0.8
    }
}
