import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

ColumnLayout {
    id: root

    property string eyebrow
    property string title
    default property alias trailing: side.data

    Layout.fillWidth: true
    spacing: 0

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.large

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                visible: root.eyebrow !== ""
                text: root.eyebrow
                font: Tokens.font.body.medium
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledText {
                text: root.title
                font.family: Tokens.font.headline.medium.family
                font.pointSize: Tokens.font.headline.medium.pointSize * 1.35
                font.weight: Font.Normal
                color: Colours.palette.m3onSurface
            }
        }

        RowLayout {
            id: side

            Layout.alignment: Qt.AlignBottom
            spacing: Tokens.spacing.large
        }
    }
}
