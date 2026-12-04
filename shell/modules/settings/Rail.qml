pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services

Item {
    id: root

    implicitWidth: 108

    ColumnLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.extraLarge
        spacing: Tokens.spacing.small

        IconButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: Tokens.spacing.large
            icon: "close"
            type: IconButton.Text
            onClicked: SettingsUi.close()
        }

        Repeater {
            model: SettingsUi.categories

            ColumnLayout {
                id: item

                required property var modelData

                readonly property bool active: SettingsUi.query.trim() === "" && SettingsUi.page === modelData.id

                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                StyledRect {
                    visible: !!item.modelData.separated
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: Tokens.spacing.small
                    Layout.bottomMargin: Tokens.spacing.small
                    implicitWidth: 40
                    implicitHeight: 1
                    color: Colours.palette.m3outlineVariant
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: pill.implicitHeight + label.implicitHeight + 4

                    StyledRect {
                        id: pill

                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitWidth: item.active ? 56 : 32
                        implicitHeight: 32
                        radius: Tokens.rounding.full
                        color: item.active ? Colours.palette.m3secondaryContainer : "transparent"

                        Behavior on implicitWidth {
                            Anim {
                                type: Anim.FastSpatial
                            }
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: item.modelData.icon
                            fill: item.active ? 1 : 0
                            color: item.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }
                    }

                    StyledText {
                        id: label

                        anchors.top: pill.bottom
                        anchors.topMargin: 4
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: root.width - Tokens.padding.small * 2
                        text: item.modelData.label
                        font: Tokens.font.label.medium
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        lineHeight: 0.9
                        horizontalAlignment: Text.AlignHCenter
                        color: item.active ? Colours.palette.m3onSurface : Colours.palette.m3onSurfaceVariant
                    }

                    StateLayer {
                        anchors.fill: undefined
                        anchors.centerIn: parent
                        implicitWidth: parent.width - Tokens.padding.small * 2
                        implicitHeight: parent.height + Tokens.padding.small
                        radius: Tokens.rounding.large
                        color: Colours.palette.m3onSurface
                        onClicked: SettingsUi.go(item.modelData.id)
                    }
                }
            }
        }
    }
}
