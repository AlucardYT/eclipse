import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

ColumnLayout {
    id: root

    property string icon
    property string text

    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Tokens.spacing.small

    Item {
        Layout.fillHeight: true
    }

    MaterialIcon {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.icon
        fontStyle: Tokens.font.icon.extraLarge
        color: Colours.palette.m3outline
    }

    StyledText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        font: Tokens.font.body.medium
        color: Colours.palette.m3onSurfaceVariant
    }

    Item {
        Layout.fillHeight: true
    }
}
