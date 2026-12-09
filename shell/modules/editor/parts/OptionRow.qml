import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.settings

// One tile of a Group, like the setting tiles of Configurações: an optional icon on a
// Material shape, the label and whatever control goes on the right.
// `main` is the master switch of a feature: a bigger tile in the page colour while `on`.
Item {
    id: root

    property string text
    property string subtext
    property string icon
    property bool main
    property bool on
    default property alias trailing: tail.data

    Layout.fillWidth: true
    implicitHeight: Math.max(main ? 72 : 60, layout.implicitHeight + Tokens.padding.large * 2)

    HoverHandler {
        id: hover
    }

    StyledRect {
        anchors.fill: parent
        radius: root.main ? Tokens.rounding.extraLarge : Tokens.rounding.large
        color: root.main && root.on ? Editor.accentContainer : Colours.tPalette.m3surfaceContainerHigh

        Behavior on color {
            CAnim {}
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
            on: root.on
            tonal: !root.on
            hovered: hover.hovered
            accent: Editor.accent
            ink: Editor.onAccent
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                text: root.text
                font: root.main ? Tokens.font.title.medium : Tokens.font.body.medium
                color: root.main && root.on ? Editor.onAccentContainer : Colours.palette.m3onSurface
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: !!root.subtext
                text: root.subtext
                font: Tokens.font.body.small
                color: root.main && root.on ? Qt.alpha(Editor.onAccentContainer, 0.8) : Colours.palette.m3onSurfaceVariant
                wrapMode: Text.WordWrap
            }
        }

        RowLayout {
            id: tail

            spacing: Tokens.spacing.small
        }
    }
}
