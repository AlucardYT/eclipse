import QtQuick
import qs.modules.widgets.ii

Item {
    id: root

    property bool shown: false
    property real renderScale: 1
    readonly property bool active: area.pressed
    readonly property bool hovered: area.containsMouse

    signal pressed(var mouse)
    signal positionChanged(var mouse)
    signal released(var mouse)
    signal canceled()
    signal doubleClicked(var mouse)

    visible: opacity > 0.001
    opacity: root.shown || root.active ? 1 : 0
    scale: opacity > 0.5 ? 1 : 0.7
    Behavior on opacity {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(root)
    }
    Behavior on scale {
        animation: Appearance.animation.elementMoveEnter.numberAnimation.createObject(root)
    }
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.rightMargin: -6
    anchors.bottomMargin: -6
    width: 40
    height: 40
    z: 99

    Rectangle {
        id: grip
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: -3
        anchors.verticalCenterOffset: -3
        width: 22
        height: 22
        radius: 7
        color: root.active || root.hovered
            ? Appearance.colors.colPrimary
            : Appearance.colors.colSecondaryContainer

        Behavior on color {
            animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(grip)
        }

        MaterialSymbol {
            anchors.centerIn: parent
            text: "open_in_full"
            iconSize: 13 * root.renderScale
            scale: 1 / root.renderScale
            font.variableAxes: ({ "FILL": 0, "wght": 400, "opsz": 20 })
            color: root.active || root.hovered
                ? Appearance.colors.colOnPrimary
                : Appearance.colors.colOnSecondaryContainer
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.SizeFDiagCursor
        preventStealing: true

        onPressed: mouse => root.pressed(mouse)
        onPositionChanged: mouse => root.positionChanged(mouse)
        onReleased: mouse => root.released(mouse)
        onCanceled: root.canceled()
        onDoubleClicked: mouse => root.doubleClicked(mouse)
    }
}
