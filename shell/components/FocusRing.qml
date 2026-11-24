import QtQuick
import qs.services

Rectangle {
    id: root

    property Item target: parent
    property bool shown
    readonly property real offset: Sunrice.focusRing.gap + Sunrice.focusRing.width

    anchors.fill: parent
    anchors.margins: -offset
    radius: (target?.radius ?? 0) + offset
    color: "transparent"
    border.width: Sunrice.focusRing.width
    border.color: Sunrice.focusRing.color
    opacity: shown && Sunrice.focusRings ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        Anim {
            type: Anim.FastEffects
        }
    }
}
