pragma ComponentBehavior: Bound

import QtQuick
import M3Shapes
import Eclipse.Config
import qs.components
import qs.services

// An icon sitting on a Material shape that reacts: it morphs and springs when
// switched on, leans when hovered and turns with `turn` (0–1, e.g. a slider value).
// Each icon name gets its own "on" shape, so a grid of them never looks stamped out.
Item {
    id: root

    property string icon
    property bool on
    property bool hovered
    property bool tonal
    // No shape at rest: it only grows in when hovered or on (the menu uses this).
    property bool bare
    property real turn: -1
    property real size: 40

    readonly property var onShapes: [MaterialShape.Cookie9Sided, MaterialShape.Sunny, MaterialShape.SoftBurst, MaterialShape.Cookie6Sided, MaterialShape.Clover4Leaf, MaterialShape.Flower, MaterialShape.Gem, MaterialShape.Pentagon, MaterialShape.Cookie7Sided, MaterialShape.Puffy]
    readonly property int seed: {
        let h = 0;
        for (let i = 0; i < icon.length; i++)
            h = (h * 31 + icon.charCodeAt(i)) % 1000003;
        return h;
    }
    readonly property int ownShape: onShapes[seed % onShapes.length]
    readonly property bool motion: !Settings.get("appearance.reducedMotion")

    // Fill and glyph when on, and the glyph at rest (the menu tints these per page).
    property color accent: Colours.palette.m3primary
    property color ink: Colours.palette.m3onPrimary
    property color restInk: tonal ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant

    readonly property color restColour: tonal ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainerHighest
    readonly property color fillColour: on ? accent : bare && !hovered ? Qt.alpha(restColour, 0) : restColour
    readonly property color inkColour: on ? ink : restInk

    property real lean: 0

    implicitWidth: size
    implicitHeight: size

    onOnChanged: if (motion)
        pop.restart()

    MaterialShape {
        id: shape

        anchors.centerIn: parent
        implicitSize: root.size
        scale: root.bare && !root.on && !root.hovered ? 0.6 : 1
        shape: root.on || root.tonal ? root.ownShape : root.hovered ? MaterialShape.Cookie4Sided : MaterialShape.Square
        color: root.fillColour
        rotation: root.lean + (root.turn >= 0 ? root.turn * 135 : 0) + (root.hovered && root.motion ? 18 : 0)

        Behavior on rotation {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on color {
            CAnim {}
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }
    }

    MaterialIcon {
        id: glyph

        anchors.centerIn: parent
        text: root.icon
        fill: root.on ? 1 : 0
        fontStyle: Tokens.font.icon.medium
        color: root.inkColour

        Behavior on fill {
            Anim {}
        }

        Behavior on color {
            CAnim {}
        }
    }

    // Switching on: the shape kicks round a quarter turn and the glyph bounces.
    SequentialAnimation {
        id: pop

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "lean"
                from: root.on ? -90 : 45
                to: 0
                duration: 520
                easing.type: Easing.OutBack
                easing.overshoot: 2.2
            }
            SequentialAnimation {
                NumberAnimation {
                    target: glyph
                    property: "scale"
                    to: root.on ? 1.3 : 0.75
                    duration: 130
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    target: glyph
                    property: "scale"
                    to: 1
                    duration: 380
                    easing.type: Easing.OutBack
                    easing.overshoot: 3
                }
            }
        }
    }
}
