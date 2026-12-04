import QtQuick
import QtQuick.Layouts
import M3Shapes
import Eclipse.Config
import qs.components
import qs.services

StyledClippingRect {
    id: root

    property string icon
    property string label
    property string value
    property string suffix
    property int shape: MaterialShape.Cookie9Sided
    property string target

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 156
    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surfaceContainer

    MaterialShape {
        x: root.width - implicitSize * 0.72
        y: root.height - implicitSize * 0.78
        implicitSize: 190
        shape: root.shape
        color: Qt.alpha(Colours.palette.m3primaryContainer, 0.55)
    }

    StateLayer {
        radius: root.radius
        color: Colours.palette.m3onSurface
        disabled: root.target === ""
        onClicked: SettingsUi.go(root.target)
    }

    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.medium

        MaterialShape {
            implicitSize: 34
            shape: MaterialShape.Cookie7Sided
            color: Colours.palette.m3primary

            MaterialIcon {
                anchors.centerIn: parent
                text: root.icon
                fill: 1
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3onPrimary
            }
        }

        StyledText {
            Layout.fillWidth: true
            text: root.label
            font: Tokens.font.label.large
            color: Colours.palette.m3onSurfaceVariant
            elide: Text.ElideRight
        }
    }

    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Tokens.padding.largeIncreased
        anchors.bottomMargin: Tokens.padding.large
        spacing: 4

        StyledText {
            id: number

            text: root.value
            font.family: Tokens.font.headline.medium.family
            font.pointSize: Tokens.font.headline.medium.pointSize * 2
            font.weight: Font.Medium
            color: Colours.palette.m3onSurface
        }

        StyledText {
            anchors.baseline: number.baseline
            visible: root.suffix !== ""
            text: root.suffix
            font: Tokens.font.title.medium
            color: Colours.palette.m3onSurfaceVariant
        }
    }
}
