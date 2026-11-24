import QtQuick
import Eclipse.Config
import qs.services

StyledRect {
    radius: Tokens.rounding.large
    color: Sunrice.enabled ? Qt.alpha(Colours.palette.m3primary, Sunrice.light ? 0.1 : 0.12) : Qt.alpha(Colours.palette.m3onSurface, 0.08)
    border.width: Sunrice.rims ? Sunrice.rim.width : 0
    border.color: Qt.alpha(Colours.palette.m3primary, Sunrice.light ? 0.3 : 0.25)
}
