import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

ColumnLayout {
    id: root

    property string title
    property bool showTitle: true
    property string action
    property bool framed: true
    default property alias content: box.data

    signal actionClicked

    Layout.fillWidth: true
    spacing: Tokens.spacing.small

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: Tokens.padding.small
        Layout.rightMargin: Tokens.padding.small
        visible: (root.showTitle && !!root.title) || !!root.action

        StyledText {
            Layout.fillWidth: true
            text: root.title
            color: Colours.palette.m3primary
            font: Tokens.font.label.large
        }

        StyledText {
            visible: !!root.action
            text: root.action
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.large

            StateLayer {
                anchors.margins: -Tokens.padding.small
                radius: Tokens.rounding.full
                onClicked: root.actionClicked()
            }
        }
    }

    StyledRect {
        Layout.fillWidth: true
        implicitHeight: box.implicitHeight
        radius: Tokens.rounding.large
        color: root.framed ? Colours.tPalette.m3surfaceContainerHigh : "transparent"

        ColumnLayout {
            id: box

            width: parent.width
            spacing: 0
        }
    }
}
