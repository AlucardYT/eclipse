pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

StyledRect {
    id: root

    property real angleDeg
    property real span
    property real thickness: 6

    x: parent.width / 2 - width / 2
    y: parent.height / 2 - span
    width: thickness
    height: span + thickness / 2
    radius: thickness / 2
    transformOrigin: Item.Bottom
    rotation: angleDeg

    Behavior on rotation {
        enabled: root.angleDeg !== 0
        RotationAnimation {
            duration: 250
            direction: RotationAnimation.Clockwise
            easing.type: Easing.OutBack
        }
    }
}
