import QtQuick
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

StyledRect {
    id: root

    property alias elevated: elev.visible

    color: Colours.tPalette.m3surface
    radius: Tokens.rounding.extraLarge

    MouseArea {
        z: -1
        anchors.fill: parent
    }

    Elevation {
        id: elev

        z: -1
        anchors.fill: parent
        radius: root.radius
        level: 2
    }
}
