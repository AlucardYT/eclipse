pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

// "On this page": every card of the page in order. The one you are reading is
// lit and a bar on the left shows how far down the page you are.
ColumnLayout {
    id: root

    property var parts: []
    property int current: -1
    property real progress

    signal jump(index: int)
    signal toTop

    spacing: 2

    StyledText {
        Layout.leftMargin: Tokens.padding.large
        Layout.bottomMargin: Tokens.spacing.small
        text: Tr.tr("On this page").toUpperCase()
        font: Tokens.font.label.small
        color: Colours.palette.m3outline
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: list.implicitHeight

        // Reading progress.
        StyledRect {
            x: 2
            width: 3
            height: parent.height
            radius: 2
            color: Qt.alpha(Colours.palette.m3outlineVariant, 0.6)

            StyledRect {
                width: parent.width
                height: parent.height * Math.max(0, Math.min(1, root.progress))
                radius: 2
                color: SettingsUi.accent
            }
        }

        ColumnLayout {
            id: list

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Tokens.padding.medium
            spacing: 2

            Repeater {
                model: root.parts

                StyledRect {
                    id: row

                    required property var modelData
                    required property int index
                    readonly property bool active: index === root.current

                    Layout.fillWidth: true
                    implicitHeight: 40
                    radius: Tokens.rounding.full
                    color: active ? Qt.alpha(SettingsUi.accent, 0.16) : "transparent"

                    Behavior on color {
                        CAnim {}
                    }

                    StateLayer {
                        radius: row.radius
                        color: Colours.palette.m3onSurface
                        onClicked: root.jump(row.index)
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.rightMargin: Tokens.padding.medium
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: row.modelData.icon
                            fill: row.active ? 1 : 0
                            fontStyle: Tokens.font.icon.small
                            color: SettingsUi.accent
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: row.modelData.label
                            font: Tokens.font.label.large
                            color: row.active ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                            elide: Text.ElideRight
                        }

                        StyledRect {
                            visible: row.modelData.off
                            implicitWidth: 6
                            implicitHeight: 6
                            radius: 3
                            color: Colours.palette.m3outline
                        }
                    }
                }
            }
        }
    }

    StyledRect {
        Layout.fillWidth: true
        Layout.topMargin: Tokens.spacing.medium
        Layout.leftMargin: Tokens.padding.medium
        implicitHeight: 36
        radius: Tokens.rounding.full
        color: "transparent"
        opacity: root.progress > 0.02 ? 1 : 0

        Behavior on opacity {
            Anim {}
        }

        StateLayer {
            radius: parent.radius
            color: Colours.palette.m3onSurface
            onClicked: root.toTop()
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.medium
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: "vertical_align_top"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3outline
            }

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Back to top")
                font: Tokens.font.label.large
                color: Colours.palette.m3outline
            }
        }
    }

    StyledText {
        Layout.fillWidth: true
        Layout.topMargin: Tokens.spacing.small
        Layout.leftMargin: Tokens.padding.large
        text: `Alt ↑↓  ${Tr.tr("sections")}\nAlt ←→  ${Tr.tr("areas")}`
        font: Tokens.font.label.medium
        color: Colours.palette.m3outline
        wrapMode: Text.WordWrap
    }
}
