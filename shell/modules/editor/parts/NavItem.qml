import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.settings

// A tile of a Group that opens something: icon on a Material shape that leans when
// hovered, label, and a chevron.
Item {
    id: root

    property string icon
    property string text
    property string subtext
    property string trailingIcon: "chevron_right"

    signal clicked

    Layout.fillWidth: true
    implicitHeight: Math.max(60, layout.implicitHeight + Tokens.padding.medium * 2)

    HoverHandler {
        id: hover
    }

    StyledRect {
        id: tile

        anchors.fill: parent
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainerHigh

        StateLayer {
            radius: tile.radius
            onClicked: root.clicked()
        }
    }

    RowLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        spacing: Tokens.spacing.medium

        ShapeIcon {
            visible: !!root.icon
            icon: root.icon
            tonal: true
            hovered: hover.hovered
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
