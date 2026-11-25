import QtQuick
import qs.services

StyledClippingRect {
    id: root

    property int level: Surface.Base
    property bool layered: true
    property bool rim: Sunrice.rims
    property bool accentRim: false

    color: {
        const p = layered ? Colours.tPalette : Colours.palette;
        switch (level) {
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

    Rectangle {
        anchors.fill: parent
        z: 100
        visible: root.rim || root.accentRim
        radius: root.radius
        topLeftRadius: root.topLeftRadius
        topRightRadius: root.topRightRadius
        bottomLeftRadius: root.bottomLeftRadius
        bottomRightRadius: root.bottomRightRadius
        color: "transparent"
        border.width: Sunrice.rim.width
        border.color: root.accentRim ? Sunrice.rim.accent : Sunrice.rim.strong
    }
}
