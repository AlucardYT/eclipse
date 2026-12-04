pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    readonly property bool compact: !!Settings.get("settings.compactMenu")

    implicitWidth: compact ? 84 : 272
    clip: true

    Behavior on implicitWidth {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    ColumnLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.extraLarge
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        spacing: 2

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            spacing: Tokens.spacing.small

            IconButton {
                icon: root.compact ? "menu" : "menu_open"
                type: IconButton.Text
                onClicked: Settings.set("settings.compactMenu", !root.compact)
            }

            StyledText {
                Layout.fillWidth: true
                visible: !root.compact
                text: Tr.tr("Settings")
                font: Tokens.font.title.medium
                elide: Text.ElideRight
            }

            IconButton {
                visible: !root.compact
                icon: "close"
                type: IconButton.Text
                onClicked: SettingsUi.close()
            }
        }

        Repeater {
            model: SettingsUi.categories

            ColumnLayout {
                id: item

                required property var modelData

                readonly property bool active: SettingsUi.query.trim() === "" && SettingsUi.page === modelData.id

                Layout.fillWidth: true
                spacing: 0

                StyledRect {
                    visible: !!item.modelData.separated
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.medium
                    Layout.bottomMargin: Tokens.spacing.medium
                    Layout.leftMargin: Tokens.padding.medium
                    Layout.rightMargin: Tokens.padding.medium
                    implicitHeight: 1
                    color: Colours.palette.m3outlineVariant
                }

                StyledRect {
                    id: row

                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Tokens.rounding.full
                    color: item.active ? Colours.palette.m3secondaryContainer : "transparent"

                    Behavior on color {
                        CAnim {}
                    }

                    StateLayer {
                        radius: row.radius
                        color: item.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        onClicked: SettingsUi.go(item.modelData.id)
                    }

                    MaterialIcon {
                        id: icon

                        anchors.verticalCenter: parent.verticalCenter
                        x: root.compact ? (row.width - width) / 2 : Tokens.padding.large
                        text: item.modelData.icon
                        fill: item.active ? 1 : 0
                        fontStyle: Tokens.font.icon.medium
                        color: item.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant

                        Behavior on x {
                            Anim {
                                type: Anim.DefaultSpatial
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: icon.right
                        anchors.leftMargin: Tokens.spacing.large
                        anchors.right: parent.right
                        anchors.rightMargin: Tokens.padding.medium
                        opacity: root.compact ? 0 : 1
                        text: item.modelData.label
                        font: Tokens.font.label.large
                        color: item.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        elide: Text.ElideRight

                        Behavior on opacity {
                            Anim {
                                type: Anim.FastEffects
                            }
                        }
                    }
                }
            }
        }
    }
}
