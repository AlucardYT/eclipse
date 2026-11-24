import QtQuick
import qs.services

StyledRect {
    id: root

    enum Level {
        Lowest,
        Low,
        Base,
        High,
        Highest
    }

    property int level: Surface.Base
    property bool layered: true
    property bool rim: Sunrice.rims
    property bool accentRim: false
    property bool sheen: Sunrice.sheen
    property bool glow: false
    property color glowColour: Colours.palette.m3primary

    readonly property bool showOverlay: sheen || glowing
    readonly property bool glowing: glow && Sunrice.glow
    readonly property color overlayColour: glowing ? Qt.alpha(glowColour, Sunrice.glowTone.top.a) : Sunrice.sheenTone.top

    function levelColour(l: int): color {
        const p = layered ? Colours.tPalette : Colours.palette;
        switch (l) {
        case Surface.Lowest:
            return p.m3surfaceContainerLowest;
        case Surface.Low:
            return p.m3surfaceContainerLow;
        case Surface.High:
            return p.m3surfaceContainerHigh;
        case Surface.Highest:
            return p.m3surfaceContainerHighest;
        default:
            return p.m3surfaceContainer;
        }
    }

    color: levelColour(level)
    border.width: rim || accentRim ? Sunrice.rim.width : 0
    border.color: accentRim ? Sunrice.rim.accent : Sunrice.rim.color

    Rectangle {
        anchors.fill: parent
        visible: root.showOverlay && root.width > 0 && root.height > 0
        radius: root.radius
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius

        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.overlayColour
            }
            GradientStop {
                position: root.glowing ? Sunrice.glowTone.extent : Sunrice.sheenTone.extent
                color: Qt.alpha(root.overlayColour, 0)
            }
        }
    }
}
