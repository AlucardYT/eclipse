import QtQuick
import Eclipse.Config
import qs.components
import qs.services

StyledRect {
    id: root

    property alias text: label.text
    property string icon
    property bool selected

    signal clicked

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: 34
    radius: selected ? Tokens.rounding.full : Tokens.rounding.small
    color: selected ? Colours.palette.m3secondaryContainer : "transparent"
    border.width: selected ? 0 : 1
    border.color: Colours.palette.m3outlineVariant

    Behavior on radius {
        Anim {
            type: Anim.FastSpatial
        }
    }

    StateLayer {
        radius: root.radius
        color: Colours.palette.m3onSecondaryContainer
        onClicked: root.clicked()
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        MaterialIcon {
            visible: root.icon !== "" || root.selected
            anchors.verticalCenter: parent.verticalCenter
            text: root.selected && root.icon === "" ? "check" : root.icon
            fontStyle: Tokens.font.icon.small
            color: root.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
        }

        StyledText {
            id: label

            anchors.verticalCenter: parent.verticalCenter
            font: Tokens.font.label.large
            color: root.selected ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
        }
    }
}
