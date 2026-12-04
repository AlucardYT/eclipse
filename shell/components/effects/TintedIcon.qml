import QtQuick
import Quickshell.Widgets

IconImage {
    id: root

    property string tint: "original"
    property color colour
    property real saturation: 1

    readonly property int tintMode: ["gradient", "accent", "mono", "grey"].indexOf(tint) + 1

    asynchronous: true

    layer.enabled: tintMode > 0 || Math.abs(saturation - 1) > 0.01
    layer.effect: ShaderEffect {
        property color accent: root.colour
        property real mode: root.tintMode
        property real saturation: root.saturation

        fragmentShader: Qt.resolvedUrl("shaders/iconTint.frag.qsb")

        Behavior on accent {
            ColorAnimation { duration: 400 }
        }
    }
}
