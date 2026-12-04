import QtQuick
import Quickshell.Widgets

IconImage {
    id: root

    property string tint: "original"
    property color colour

    readonly property int tintMode: ["gradient", "accent", "mono", "grey"].indexOf(tint) + 1

    asynchronous: true

    layer.enabled: tintMode > 0
    layer.effect: ShaderEffect {
        property color accent: root.colour
        property real mode: root.tintMode

        fragmentShader: Qt.resolvedUrl("shaders/iconTint.frag.qsb")

        Behavior on accent {
            ColorAnimation { duration: 400 }
        }
    }
}
