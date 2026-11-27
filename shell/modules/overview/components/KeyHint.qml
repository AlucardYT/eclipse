import QtQuick
import Eclipse.Config
import qs.components
import qs.services

StyledRect {
    id: root

    property alias text: label.text

    implicitWidth: label.implicitWidth + Tokens.padding.small * 2
    implicitHeight: label.implicitHeight + Tokens.padding.extraSmall * 2
    radius: Tokens.rounding.small
    color: Colours.palette.m3surfaceContainerHigh
    border.width: 1
    border.color: Colours.palette.m3outlineVariant

    StyledText {
        id: label

        anchors.centerIn: parent
        font: Tokens.font.label.builders.small.weight(Font.Bold).build()
        color: Colours.palette.m3primary
    }
}
