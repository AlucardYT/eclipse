pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.i18n

Item {
    id: root

    property bool narrow
    property bool peek
    readonly property bool compact: (narrow || !!Settings.get("settings.compactMenu")) && !peek

    function toggle(): void {
        if (narrow)
            peek = !peek;
        else
            Settings.set("settings.compactMenu", !compact);
    }

    function focusSearch(): void {
        if (compact) {
            if (narrow)
                peek = true;
            else
                Settings.set("settings.compactMenu", false);
        }
        search.forceActiveFocus();
    }

    onNarrowChanged: peek = false

    Connections {
        target: SettingsUi

        function onPageChanged(): void {
            root.peek = false;
        }
    }

    implicitWidth: compact ? 88 : 340
    clip: true

    Behavior on implicitWidth {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    ColumnLayout {
        id: head

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.extraLarge
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconButton {
                icon: root.compact ? "menu" : "menu_open"
                type: IconButton.Text
                onClicked: root.toggle()
            }

            StyledText {
                Layout.fillWidth: true
                visible: !root.compact
                text: Tr.tr("Settings")
                font: Tokens.font.title.medium
                elide: Text.ElideRight
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            implicitHeight: 48

            SearchField {
                id: search

                anchors.fill: parent
                visible: !root.compact
            }

            IconButton {
                anchors.centerIn: parent
                visible: root.compact
                icon: "search"
                type: IconButton.Tonal
                onClicked: root.focusSearch()
            }
        }
    }

    StyledFlickable {
        id: list

        anchors.top: head.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Tokens.padding.large
        anchors.rightMargin: Tokens.padding.large
        contentHeight: items.implicitHeight + Tokens.padding.large
        flickableDirection: Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ColumnLayout {
            id: items

            width: list.width
            spacing: 2

            Repeater {
                model: SettingsUi.categories

                ColumnLayout {
                    id: item

                    required property var modelData
                    required property int index

                    readonly property string group: modelData.group ?? ""
                    readonly property bool groupStart: group !== "" && (SettingsUi.categories[index - 1]?.group ?? "") !== group
                    readonly property bool active: SettingsUi.query.trim() === "" && SettingsUi.page === modelData.id
                    readonly property color hue: SettingsUi.shade(Colours.palette.m3primary, modelData.id)

                    Layout.fillWidth: true
                    spacing: 0

                    StyledRect {
                        visible: !!item.modelData.separated
                        Layout.fillWidth: true
                        Layout.topMargin: Tokens.spacing.small
                        Layout.bottomMargin: Tokens.spacing.small
                        Layout.leftMargin: Tokens.padding.medium
                        Layout.rightMargin: Tokens.padding.medium
                        implicitHeight: 1
                        color: Colours.palette.m3outlineVariant
                    }

                    Item {
                        visible: item.groupStart
                        Layout.fillWidth: true
                        implicitHeight: root.compact ? Tokens.spacing.medium : 34

                        StyledText {
                            id: groupLabel

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.leftMargin: Tokens.padding.medium
                            anchors.bottomMargin: Tokens.spacing.small
                            opacity: root.compact ? 0 : 1
                            text: item.group.toUpperCase()
                            font: Tokens.font.label.small
                            color: Colours.palette.m3outline
                            elide: Text.ElideRight

                            Behavior on opacity {
                                Anim {
                                    type: Anim.FastEffects
                                }
                            }
                        }
                    }

                    StyledRect {
                        id: row

                        Layout.fillWidth: true
                        implicitHeight: item.active && !root.compact ? 60 : 46
                        radius: Tokens.rounding.full
                        color: item.active ? Qt.alpha(SettingsUi.shade(Colours.palette.m3primaryContainer, item.modelData.id), 0.55) : "transparent"

                        Behavior on color {
                            CAnim {}
                        }

                        Behavior on implicitHeight {
                            Anim {
                                type: Anim.DefaultSpatial
                            }
                        }

                        HoverHandler {
                            id: rowHover
                        }

                        StateLayer {
                            radius: row.radius
                            color: item.active ? SettingsUi.shade(Colours.palette.m3onPrimaryContainer, item.modelData.id) : Colours.palette.m3onSurface
                            onClicked: SettingsUi.go(item.modelData.id)
                        }

                        ShapeIcon {
                            id: bubble

                            anchors.verticalCenter: parent.verticalCenter
                            x: root.compact ? (row.width - width) / 2 : Tokens.padding.small
                            size: 38
                            bare: true
                            icon: item.modelData.icon
                            on: item.active
                            hovered: rowHover.hovered && !item.active
                            accent: item.hue
                            ink: SettingsUi.shade(Colours.palette.m3onPrimary, item.modelData.id)
                            restInk: SettingsUi.tinted ? Qt.alpha(item.hue, 0.9) : Colours.palette.m3onSurfaceVariant

                            Behavior on x {
                                Anim {
                                    type: Anim.DefaultSpatial
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: bubble.right
                            anchors.leftMargin: Tokens.spacing.medium
                            anchors.right: parent.right
                            anchors.rightMargin: Tokens.padding.large
                            spacing: 0
                            opacity: root.compact ? 0 : 1

                            Behavior on opacity {
                                Anim {
                                    type: Anim.FastEffects
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: item.modelData.label
                                font: Tokens.font.title.small
                                color: item.active ? SettingsUi.shade(Colours.palette.m3onPrimaryContainer, item.modelData.id) : Colours.palette.m3onSurfaceVariant
                                elide: Text.ElideRight

                                Behavior on color {
                                    CAnim {}
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                visible: item.active
                                text: item.modelData.description ?? ""
                                font: Tokens.font.body.small
                                color: Qt.alpha(SettingsUi.shade(Colours.palette.m3onPrimaryContainer, item.modelData.id), 0.75)
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }
}
