import QtQuick
import qs.modules.widgets.ii

MaterialShape {
    id: root
    property alias text: symbol.text
    property alias iconSize: symbol.iconSize
    property alias font: symbol.font
    property alias colSymbol: symbol.color
    property alias fill: symbol.fill
    property alias animateChange: symbol.animateChange
    property real padding: 8

    color: Appearance.colors.colSecondaryContainer
    colSymbol: Appearance.colors.colOnSecondaryContainer
    shape: MaterialShape.Shape.Clover4Leaf
    implicitSize: iconSize + padding * 2

    Behavior on rotation {
        SmoothedAnimation {
            velocity: 720
        }
    }

    Item {
        id: glyphHolder
        anchors.fill: parent

        transform: Rotation {
            origin.x: root.pivotX
            origin.y: root.pivotY
            angle: -root.rotation
        }

        MaterialSymbol {
            id: symbol
            anchors.centerIn: parent
            color: root.colSymbol
            iconSize: root.iconSize
        }
    }
}
