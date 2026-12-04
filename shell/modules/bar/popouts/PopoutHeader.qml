import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components

StyledText {
    Layout.topMargin: Tokens.padding.medium
    Layout.leftMargin: Tokens.padding.small
    Layout.rightMargin: Tokens.padding.small
    font: Tokens.font.title.small
    elide: Text.ElideRight
}
