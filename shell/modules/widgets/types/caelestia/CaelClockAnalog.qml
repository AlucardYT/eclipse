pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.services

CaelCard {
    id: root

    readonly property real dialSize: 200

    implicitWidth: dialSize + Tokens.padding.large * 2
    implicitHeight: dialSize + Tokens.padding.large * 2
    radius: width / 2

    Ref {
        service: Time
    }

    Item {
        id: dial

        anchors.centerIn: parent
        width: root.dialSize
        height: root.dialSize

        Repeater {
            model: 60

            StyledRect {
                required property int index
                readonly property bool major: index % 5 === 0

                x: dial.width / 2 - width / 2
                y: 2
                width: major ? 4 : 2
                height: major ? 12 : 5
                radius: width / 2
                color: major ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant
                transform: Rotation {
                    origin.x: width / 2
                    origin.y: dial.height / 2 - 2
                    angle: index * 6
                }
            }
        }

        CaelHand {
            span: root.dialSize * 0.27
            thickness: 8
            color: Colours.palette.m3primary
            angleDeg: (Time.hours % 12) * 30 + Time.minutes * 0.5
        }

        CaelHand {
            span: root.dialSize * 0.38
            thickness: 6
            color: Colours.palette.m3secondary
            angleDeg: Time.minutes * 6
        }

        CaelHand {
            span: root.dialSize * 0.42
            thickness: 2
            color: Colours.palette.m3tertiary
            angleDeg: Time.seconds * 6
            visible: !root.paused
        }

        StyledRect {
            anchors.centerIn: parent
            width: 12
            height: 12
            radius: 6
            color: Colours.palette.m3tertiary
        }
    }
}
