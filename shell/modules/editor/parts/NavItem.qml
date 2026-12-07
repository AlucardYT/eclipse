import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    property string icon
    property string text
    property string subtext
    property string trailingIcon: "chevron_right"
    property bool divider: true

    signal clicked

    Layout.fillWidth: true
    implicitHeight: Math.max(52, layout.implicitHeight + Tokens.padding.medium * 2)

    StyledRect {
        visible: root.divider
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        implicitHeight: 1
        color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)
    }

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.clicked()
    }

    RowLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.large
        spacing: Tokens.spacing.medium

        MaterialIcon {
            visible: !!root.icon
            text: root.icon
            color: Colours.palette.m3primary
            fontStyle: Tokens.font.icon.medium
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.text
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: !!root.subtext
                text: root.subtext
                font: Tokens.font.body.small
                color: Colours.palette.m3onSurfaceVariant
                elide: Text.ElideRight
            }
        }

        MaterialIcon {
            text: root.trailingIcon
            color: Colours.palette.m3onSurfaceVariant
        }
    }
}
