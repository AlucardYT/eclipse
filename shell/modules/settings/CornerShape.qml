pragma ComponentBehavior: Bound

import QtQuick
import M3Shapes
import Eclipse.Config
import qs.components
import qs.services

// A big Material shape peeking out of one corner of a card and cut by its rounded
// edge, like the DateShapes widget. Put it first inside the card so it sits behind.
// It morphs and spins while hovered, and grows in or out with `shown`.
StyledClippingRect {
    id: root

    property string key
    property string corner: "br"
    property real size: 220
    property real peek: 0.55
    property bool hovered
    property bool shown: true
    property color tint: Qt.alpha(Colours.palette.m3primary, 0.12)

    readonly property var shapes: [MaterialShape.Cookie9Sided, MaterialShape.Sunny, MaterialShape.SoftBurst, MaterialShape.Cookie6Sided, MaterialShape.Clover4Leaf, MaterialShape.Flower, MaterialShape.Gem, MaterialShape.Pentagon, MaterialShape.Cookie7Sided, MaterialShape.Puffy, MaterialShape.Cookie12Sided, MaterialShape.Clover8Leaf, MaterialShape.Ghostish, MaterialShape.Arch]
    readonly property int seed: {
        let h = 7;
        for (let i = 0; i < key.length; i++)
            h = (h * 37 + key.charCodeAt(i)) % 1000003;
        return h;
    }
    readonly property int restShape: shapes[seed % shapes.length]
    readonly property int hoverShape: shapes[(seed + 5) % shapes.length]
    readonly property bool motion: !Settings.get("appearance.reducedMotion")
    readonly property bool atRight: corner === "br" || corner === "tr"
    readonly property bool atBottom: corner === "br" || corner === "bl"

    property real spin: 0

    anchors.fill: parent

    MaterialShape {
        id: shape

        implicitSize: root.size
        x: root.atRight ? root.width - root.size * root.peek : -root.size * (1 - root.peek)
        y: root.atBottom ? root.height - root.size * root.peek : -root.size * (1 - root.peek)
        shape: root.hovered ? root.hoverShape : root.restShape
        color: root.tint
        rotation: (root.seed % 90) + root.spin
        scale: root.shown ? 1 : 0.2
        opacity: root.shown ? 1 : 0

        Behavior on scale {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }

        Behavior on x {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on y {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on implicitSize {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on color {
            CAnim {}
        }
    }

    // Only turns while the pointer is on the card, so idle pages don't keep repainting.
    NumberAnimation on spin {
        running: root.hovered && root.motion && root.shown
        from: root.spin
        to: root.spin + 360
        duration: 9000
        loops: Animation.Infinite
    }

    // A small kick whenever the shape appears, so switching on feels physical.
    onShownChanged: if (shown && motion)
        kick.restart()

    NumberAnimation {
        id: kick

        target: root
        property: "spin"
        from: root.spin - 70
        to: root.spin
        duration: 650
        easing.type: Easing.OutBack
        easing.overshoot: 1.8
    }
}
