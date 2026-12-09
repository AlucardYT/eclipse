import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

// A card of the inspector, made like the section cards of Configurações: a title with
// its icon and a fading rule, then the rows as separate tiles with a small gap.
// `framed: false` drops the card for content that brings its own (bar zones, pages).
ColumnLayout {
    id: root

    property string title
    property string icon
    property bool showTitle: true
    property string action
    property bool framed: true
    default property alias content: box.data
    // Buttons on the right of the title.
    property alias tools: toolRow.data

    readonly property bool headed: (showTitle && !!title) || !!action || toolRow.children.length > 0
    readonly property real pad: framed ? Tokens.padding.medium : 0

    signal actionClicked

    Layout.fillWidth: true
    spacing: 0

    StyledRect {
        Layout.fillWidth: true
        implicitHeight: inner.implicitHeight + root.pad * 2
        radius: Tokens.rounding.extraLarge
        color: root.framed ? Colours.tPalette.m3surfaceContainer : "transparent"
        border.width: root.framed ? 1 : 0
        border.color: Colours.palette.m3outlineVariant

        ColumnLayout {
            id: inner

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: root.pad
            spacing: Tokens.spacing.small

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Tokens.padding.small
                Layout.topMargin: root.framed ? Tokens.spacing.extraSmall : 0
                Layout.bottomMargin: Tokens.spacing.extraSmall
                visible: root.headed
                spacing: Tokens.spacing.small

                MaterialIcon {
                    visible: root.showTitle && !!root.icon
                    text: root.icon
                    fill: 1
                    fontStyle: Tokens.font.icon.small
                    color: Editor.accent
                }

                StyledText {
                    visible: root.showTitle && !!root.title
                    text: root.title
                    font: Tokens.font.title.small
                    color: Editor.accent
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: Tokens.spacing.small
                    implicitHeight: 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal

                        GradientStop {
                            position: 0
                            color: Qt.alpha(Editor.accent, 0.35)
                        }
                        GradientStop {
                            position: 1
                            color: "transparent"
                        }
                    }
                }

                RowLayout {
                    id: toolRow

                    spacing: Tokens.spacing.extraSmall
                }

                StyledRect {
                    visible: !!root.action
                    implicitWidth: actionText.implicitWidth + Tokens.padding.large * 2
                    implicitHeight: 32
                    radius: Tokens.rounding.full
                    color: Editor.accentContainer

                    StateLayer {
                        radius: parent.radius
                        color: Editor.onAccentContainer
                        onClicked: root.actionClicked()
                    }

                    StyledText {
                        id: actionText

                        anchors.centerIn: parent
                        text: root.action
                        color: Editor.onAccentContainer
                        font: Tokens.font.label.large
                    }
                }
            }

            ColumnLayout {
                id: box

                Layout.fillWidth: true
                spacing: Tokens.spacing.small
            }
        }
    }
}
