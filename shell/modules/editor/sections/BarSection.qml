pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.modules.nexus.common
import qs.i18n

StyledFlickable {
    id: root

    required property Item panel

    readonly property string placement: GlobalConfig.bar.position

    contentHeight: column.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick

    SmoothWheel {
        goal: root
    }

    ColumnLayout {
        id: column

        width: root.width
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            text: Tr.tr("Position")
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            columns: 4
            columnSpacing: Tokens.spacing.small

            Repeater {
                model: [
                    {
                        id: "left",
                        label: Tr.tr("Left")
                    },
                    {
                        id: "top",
                        label: Tr.tr("Top")
                    },
                    {
                        id: "right",
                        label: Tr.tr("Right")
                    },
                    {
                        id: "bottom",
                        label: Tr.tr("Bottom")
                    }
                ]

                StyledRect {
                    id: side

                    required property var modelData
                    readonly property bool selected: root.placement === modelData.id
                    readonly property bool vertical: modelData.id === "left" || modelData.id === "right"

                    Layout.fillWidth: true
                    implicitHeight: 92
                    radius: Tokens.rounding.large
                    color: selected ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        onClicked: {
                            GlobalConfig.bar.position = side.modelData.id;
                            GlobalConfig.save();
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small
                        spacing: Tokens.spacing.extraSmall

                        StyledRect {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 64
                            implicitHeight: 42
                            radius: Tokens.rounding.small
                            color: Colours.palette.m3surfaceContainerLowest
                            border.width: 1
                            border.color: Colours.palette.m3outlineVariant

                            StyledRect {
                                x: side.modelData.id === "right" ? parent.width - width - 3 : 3
                                y: side.modelData.id === "bottom" ? parent.height - height - 3 : 3
                                width: side.vertical ? 7 : parent.width - 6
                                height: side.vertical ? parent.height - 6 : 7
                                radius: 3
                                color: side.selected ? Colours.palette.m3primary : Colours.palette.m3outline
                            }
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: side.modelData.label
                            horizontalAlignment: Text.AlignHCenter
                            color: side.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.medium
                        }
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Always visible")
            subtext: Tr.tr("When off, the bar hides until you touch the edge")
            checked: GlobalConfig.bar.persistent
            onToggled: {
                GlobalConfig.bar.persistent = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Open on hover")
            subtext: Tr.tr("Bar panels open on hover")
            checked: GlobalConfig.bar.showOnHover
            onToggled: {
                GlobalConfig.bar.showOnHover = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Scroll to switch workspace")
            checked: GlobalConfig.bar.scrollActions.workspaces
            onToggled: {
                GlobalConfig.bar.scrollActions.workspaces = checked;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Scroll to change volume")
            checked: GlobalConfig.bar.scrollActions.volume
            onToggled: {
                GlobalConfig.bar.scrollActions.volume = checked;
                GlobalConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Items")
        }

        NavRow {
            first: true
            icon: "drag_indicator"
            text: Tr.tr("Bar items")
            subtext: Tr.tr("Order and visibility")
            onClicked: root.panel.openNexus(6, 6)
        }

        NavRow {
            icon: "toggle_on"
            text: Tr.tr("Status icons")
            subtext: Tr.tr("Sound, mic, network, battery…")
            onClicked: root.panel.openNexus(6, 10)
        }

        NavRow {
            icon: "view_week"
            text: Tr.tr("Workspaces")
            onClicked: root.panel.openNexus(6, 7)
        }

        NavRow {
            icon: "schedule"
            text: Tr.tr("Clock")
            onClicked: root.panel.openNexus(6, 11)
        }

        NavRow {
            icon: "apps"
            text: Tr.tr("System tray")
            onClicked: root.panel.openNexus(6, 9)
        }

        NavRow {
            last: true
            icon: "tune"
            text: Tr.tr("More bar options")
            onClicked: root.panel.openNexus(6, 2)
        }
    }
}
