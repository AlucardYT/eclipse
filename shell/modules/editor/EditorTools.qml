pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    implicitWidth: row.implicitWidth + Tokens.padding.small * 2
    implicitHeight: 60
    radius: Tokens.rounding.full
    color: Colours.palette.m3surfaceContainer
    border.width: 1
    border.color: Colours.palette.m3outlineVariant

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: [
                {
                    page: "add",
                    icon: "add",
                    label: Tr.tr("Widgets"),
                    count: Widgets.doMonitor(Editor.monitor).length
                },
                {
                    page: "elements",
                    icon: "graphic_eq",
                    label: Tr.tr("Elements")
                },
                {
                    divider: true
                },
                {
                    page: "wallpaper",
                    icon: "wallpaper",
                    label: Tr.tr("Wallpaper")
                },
                {
                    page: "bar",
                    icon: "side_navigation",
                    label: Tr.tr("Bar")
                },
                {
                    page: "dock",
                    icon: "dock_to_bottom",
                    label: Tr.tr("Dock"),
                    hidden: !Features.on("dock")
                },
                {
                    page: "dashboard",
                    icon: "dashboard",
                    label: Tr.tr("Dashboard")
                },
                {
                    divider: true
                },
                {
                    page: "lock",
                    icon: "lock",
                    label: Tr.tr("Lock Screen")
                },
                {
                    page: "shell",
                    icon: "home",
                    label: Tr.tr("Main")
                }
            ]

            Item {
                id: slot

                required property var modelData

                Layout.leftMargin: modelData.divider ? Tokens.spacing.small : Tokens.padding.small / 2
                Layout.rightMargin: modelData.divider ? Tokens.spacing.small / 2 : 0
                visible: !modelData.hidden
                implicitWidth: modelData.divider ? 1 : tab.implicitWidth
                implicitHeight: modelData.divider ? 28 : tab.implicitHeight

                Rectangle {
                    anchors.fill: parent
                    visible: !!slot.modelData.divider
                    color: Colours.palette.m3outlineVariant
                }

                StyledRect {
                    id: tab

                    readonly property var modelData: slot.modelData
                    readonly property bool chosen: !!modelData.page && (Editor.page === modelData.page || Editor.parents[Editor.page] === modelData.page)

                    visible: !modelData.divider
                    implicitHeight: 48
                    implicitWidth: chosen ? tabContent.implicitWidth + Tokens.padding.large * 2 : Math.max(48, tabContent.implicitWidth + Tokens.padding.medium * 2)
                    radius: Tokens.rounding.full
                    color: chosen ? Colours.palette.m3secondaryContainer : "transparent"

                    Behavior on implicitWidth {
                        Anim {}
                    }

                    StateLayer {
                        color: tab.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        onClicked: Editor.page === tab.modelData.page ? Editor.back() : Editor.show(tab.modelData.page)
                    }

                    RowLayout {
                        id: tabContent

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: tab.modelData.icon ?? ""
                            color: tab.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            fill: tab.chosen ? 1 : 0
                            fontStyle: Tokens.font.icon.medium
                        }

                        StyledText {
                            visible: tab.chosen
                            text: tab.modelData.label ?? ""
                            color: Colours.palette.m3onSecondaryContainer
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            visible: !tab.chosen && tab.modelData.count !== undefined
                            text: tab.modelData.count ?? ""
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.large
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.leftMargin: Tokens.spacing.small
            Layout.rightMargin: Tokens.spacing.small
            implicitWidth: 1
            implicitHeight: 28
            color: Colours.palette.m3outlineVariant
        }

        IconButton {
            icon: "grid_4x4"
            type: IconButton.Text
            checked: Widgets.gridActive
            isToggle: true
            onClicked: Widgets.setGrid({
                ativa: !Widgets.gridActive
            })
        }

        IconButton {
            icon: "undo"
            type: IconButton.Text
            disabled: !Widgets.canUndo
            onClicked: Widgets.undo()
        }

        IconButton {
            icon: "redo"
            type: IconButton.Text
            disabled: !Widgets.canRedo
            onClicked: Widgets.redo()
        }

        IconButton {
            icon: Editor.panelOpen ? "right_panel_close" : "right_panel_open"
            type: IconButton.Text
            onClicked: Editor.panelOpen = !Editor.panelOpen
        }

        IconTextButton {
            Layout.rightMargin: Tokens.padding.small
            icon: "check"
            text: Tr.tr("Done")
            type: IconTextButton.Filled
            onClicked: Editor.close()
        }
    }
}
