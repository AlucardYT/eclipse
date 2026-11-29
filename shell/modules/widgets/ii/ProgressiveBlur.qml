import QtQuick
import qs.modules.widgets.ii

ShaderEffect {
    property var source
    property real blurStart: 0.5
    property real blurEnd: 1
    property real maxRadius: 16
    property real endOpacity: 1
    property bool verticalAxis: true
    property bool towardStart: false
    readonly property real itemWidth: width
    readonly property real itemHeight: height
    readonly property real vertical: verticalAxis ? 1 : 0
    readonly property real reversed: towardStart ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/progressiveBlur.frag.qsb")
}
