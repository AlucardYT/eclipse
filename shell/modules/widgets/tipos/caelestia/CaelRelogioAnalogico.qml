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

// Relógio analógico com marcações e ponteiros em cápsula (ex-"Dial Clock" do ii).
Cartao {
    id: root

    readonly property real tam: 200

    implicitWidth: tam + Tokens.padding.large * 2
    implicitHeight: tam + Tokens.padding.large * 2
    radius: width / 2

    Ref {
        service: Time
    }

    Item {
        id: mostrador

        anchors.centerIn: parent
        width: root.tam
        height: root.tam

        Repeater {
            model: 60

            StyledRect {
                required property int index
                readonly property bool hora: index % 5 === 0

                x: mostrador.width / 2 - width / 2
                y: 2
                width: hora ? 4 : 2
                height: hora ? 12 : 5
                radius: width / 2
                color: hora ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant
                transform: Rotation {
                    origin.x: width / 2
                    origin.y: mostrador.height / 2 - 2
                    angle: index * 6
                }
            }
        }

        Ponteiro {
            comprimento: root.tam * 0.27
            espessura: 8
            color: Colours.palette.m3primary
            angulo: (Time.hours % 12) * 30 + Time.minutes * 0.5
        }

        Ponteiro {
            comprimento: root.tam * 0.38
            espessura: 6
            color: Colours.palette.m3secondary
            angulo: Time.minutes * 6
        }

        Ponteiro {
            comprimento: root.tam * 0.42
            espessura: 2
            color: Colours.palette.m3tertiary
            angulo: Time.seconds * 6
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
