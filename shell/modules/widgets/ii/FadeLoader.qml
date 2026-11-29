import QtQuick
import qs.modules.widgets.ii

Loader {
    id: root
    property bool shown: true
    property alias fade: opacityBehavior.enabled
    property alias animation: opacityBehavior.animation
    property bool keepAlive: true
    opacity: shown ? 1 : 0
    visible: opacity > 0
    active: keepAlive ? true : shown

    Behavior on opacity {
        id: opacityBehavior
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }
}
