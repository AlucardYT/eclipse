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
}
