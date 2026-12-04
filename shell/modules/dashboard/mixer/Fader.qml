import QtQuick
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    property real value
    property real from: 0
    property real to: 1
    property real step: 0.01
    property bool bipolar
    property bool active: true
    property string icon
    property string image
    readonly property bool dragging: area.pressed
    readonly property real fraction: Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property real centre: bipolar ? 0.5 : 0

    signal moved(real v)

    function valueAt(y: real): real {
        const f = 1 - Math.max(0, Math.min(1, y / height));
        const raw = from + f * (to - from);
        return Math.round(raw / step) * step;
    }

    implicitWidth: 56
    implicitHeight: 200

    StyledClippingRect {
        id: track

        anchors.fill: parent
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainerHighest

        StyledRect {
            id: fill

            readonly property real hi: Math.max(root.fraction, root.centre)
            readonly property real lo: Math.min(root.fraction, root.centre)

            anchors.left: parent.left
            anchors.right: parent.right
            y: (1 - hi) * parent.height
            height: Math.max(root.bipolar ? 3 : 0, (hi - lo) * parent.height)
            radius: root.bipolar ? Tokens.rounding.small : 0
            color: root.active ? Colours.palette.m3primary : Colours.palette.m3outline

            Behavior on y {
                enabled: !root.dragging

                Anim {
                    type: Anim.FastSpatial
                }
            }

            Behavior on height {
                enabled: !root.dragging

                Anim {
                    type: Anim.FastSpatial
                }
            }

            Behavior on color {
                CAnim {}
            }
        }

        StyledRect {
            visible: root.bipolar
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - height / 2
            implicitWidth: parent.width * 0.4
            implicitHeight: 2
            radius: 1
            color: Qt.alpha(Colours.palette.m3onSurface, 0.3)
        }

        MaterialIcon {
            visible: !!root.icon && !root.image
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Tokens.padding.medium
            text: root.icon
            fontStyle: Tokens.font.icon.medium
            color: root.fraction > 0.12 && !root.bipolar ? (root.active ? Colours.palette.m3onPrimary : Colours.palette.m3surface) : Colours.palette.m3onSurfaceVariant
        }

        Image {
            visible: !!root.image
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Tokens.padding.small
            width: Math.min(32, parent.width - Tokens.padding.small * 2)
            height: width
            source: root.image
            sourceSize: Qt.size(64, 64)
            opacity: root.active ? 1 : 0.5
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        cursorShape: Qt.SizeVerCursor
        preventStealing: true
        onPressed: e => root.moved(root.valueAt(e.y))
        onPositionChanged: e => {
            if (pressed)
                root.moved(root.valueAt(e.y));
        }
        onDoubleClicked: if (root.bipolar)
            root.moved((root.from + root.to) / 2)
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => {
            const dir = e.angleDelta.y > 0 ? 1 : -1;
            root.moved(Math.max(root.from, Math.min(root.to, root.value + dir * Math.max(root.step, (root.to - root.from) / 20))));
        }
    }
}
