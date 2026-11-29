import QtQuick
import qs.modules.widgets.ii

ShaderEffect {
    property var source
    property real startClear: 0
    property real startSolid: 0
    property real endSolid: 1
    property real endClear: 1
    property bool verticalAxis: true
    readonly property real vertical: verticalAxis ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/edgeFadeMask.frag.qsb")
}
