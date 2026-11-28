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

// Ponteiro de relógio analógico: gira em volta do centro do pai.
StyledRect {
    id: root

    property real angulo
    property real comprimento
    property real espessura: 6

    x: parent.width / 2 - width / 2
    y: parent.height / 2 - comprimento
    width: espessura
    height: comprimento + espessura / 2
    radius: espessura / 2
    transformOrigin: Item.Bottom
    rotation: angulo

    Behavior on rotation {
        enabled: root.angulo !== 0
        RotationAnimation {
            duration: 250
            direction: RotationAnimation.Clockwise
            easing.type: Easing.OutBack
        }
    }
}
