import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.images
import qs.services

// Fundo da tela de bloqueio (e da prévia no editor): wallpaper ou a tela capturada, com zoom,
// desfoque, saturação e brilho (services/Bloqueio.qml). Com uma forma escolhida, o wallpaper
// aparece nítido recortado nela, no meio, sobre o fundo desfocado ou liso.
Item {
    id: root

    // captura da tela em vez do wallpaper (só no bloqueio de verdade)
    property bool usarTela: false
    property ShellScreen tela: null

    readonly property bool comForma: Bloqueio.forma >= 0
    readonly property real ladoForma: Math.min(width, height) * Bloqueio.formaTamanho

    // a imagem crua, com zoom (escondida: os efeitos leem dela)
    Item {
        id: origem

        anchors.fill: parent
        visible: false
        layer.enabled: true

        Loader {
            anchors.fill: parent
            scale: Bloqueio.zoom
            sourceComponent: root.usarTela && root.tela ? capturaComp : wallpaperComp
        }
    }

    Component {
        id: wallpaperComp

        CachingImage {
            path: Wallpapers.current
        }
    }

    Component {
        id: capturaComp

        ScreencopyView {
            captureSource: root.tela
        }
    }

    // fundo inteiro
    MultiEffect {
        anchors.fill: parent
        visible: !root.comForma || Bloqueio.formaFundo !== "cor"
        source: origem
        autoPaddingEnabled: false
        blurEnabled: Bloqueio.desfoque > 0.001
        blur: Bloqueio.desfoque
        blurMax: 64
        blurMultiplier: 1
        saturation: Bloqueio.saturacao
        // com forma, o que fica em volta escurece um pouco para a forma aparecer
        brightness: Bloqueio.brilho - (root.comForma ? 0.18 : 0)
    }

    Rectangle {
        anchors.fill: parent
        visible: root.comForma && Bloqueio.formaFundo === "cor"
        color: Colours.palette.m3surface
    }

    // ---- wallpaper nítido dentro da forma ----

    Item {
        id: mascara

        anchors.fill: parent
        visible: false
        layer.enabled: true

        MaterialShape {
            anchors.centerIn: parent
            width: root.ladoForma
            height: root.ladoForma
            shape: Math.max(0, Bloqueio.forma)
            color: "white"
        }
    }

    MultiEffect {
        anchors.fill: parent
        visible: root.comForma
        source: origem
        autoPaddingEnabled: false
        saturation: Bloqueio.saturacao
        brightness: Bloqueio.brilho
        maskEnabled: true
        maskSource: mascara
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.5
    }
}
