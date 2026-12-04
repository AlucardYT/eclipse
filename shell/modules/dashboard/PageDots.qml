pragma ComponentBehavior: Bound

import QtQuick
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    property int count
    property int current

    signal picked(index: int)

    implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
    implicitHeight: 20

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        Repeater {
            model: root.count

            StyledRect {
                id: dot

                required property int index
                readonly property bool active: index === root.current

                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: active ? 22 : 8
                implicitHeight: 8
                radius: Tokens.rounding.full
                color: active ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurfaceVariant, 0.45)

                Behavior on implicitWidth {
                    Anim {}
                }

                Behavior on color {
                    CAnim {}
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(dot.index)
                }
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const step = event.angleDelta.y < 0 || event.angleDelta.x < 0 ? 1 : -1;
            root.picked(Math.max(0, Math.min(root.count - 1, root.current + step)));
        }
    }
}
