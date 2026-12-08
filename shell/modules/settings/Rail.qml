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
                            text: item.group
                            font: Tokens.font.label.large
                            color: Colours.palette.m3primary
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
                        implicitHeight: 44
                        radius: Tokens.rounding.large
                        color: item.active ? Colours.tPalette.m3surfaceContainerHighest : "transparent"

                        Behavior on color {
                            CAnim {}
                        }

                        StateLayer {
                            radius: row.radius
                            color: Colours.palette.m3onSurface
                            onClicked: SettingsUi.go(item.modelData.id)
                        }

                        StyledRect {
                            id: bubble

                            anchors.verticalCenter: parent.verticalCenter
                            x: root.compact ? (row.width - width) / 2 : Tokens.padding.medium
                            implicitWidth: 36
                            implicitHeight: 36
                            radius: Tokens.rounding.full
                            color: item.active ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer

                            Behavior on x {
                                Anim {
                                    type: Anim.DefaultSpatial
                                }
                            }

                            Behavior on color {
                                CAnim {}
                            }

                            MaterialIcon {
                                anchors.centerIn: parent
                                text: item.modelData.icon
                                fill: item.active ? 1 : 0
                                fontStyle: Tokens.font.icon.medium
                                color: item.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                            }
                        }

                        ColumnLayout {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: bubble.right
                            anchors.leftMargin: Tokens.spacing.large
                            anchors.right: parent.right
                            anchors.rightMargin: Tokens.padding.medium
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
                                color: Colours.palette.m3onSurface
                                elide: Text.ElideRight
                            }

                        }
                    }
                }
            }
        }
    }
}
