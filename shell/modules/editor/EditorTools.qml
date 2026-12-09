pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.settings

StyledRect {
    id: root

    implicitWidth: row.implicitWidth + Tokens.padding.small * 2
    implicitHeight: 60
    radius: Tokens.rounding.full
    color: Colours.tPalette.m3surfaceContainer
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
                    readonly property color hue: Editor.paint(modelData.page ?? "", "")

                    visible: !modelData.divider
                    implicitHeight: 48
                    implicitWidth: tabContent.implicitWidth + (chosen ? Tokens.padding.small + Tokens.padding.large : Tokens.padding.small * 2)
                    radius: Tokens.rounding.full
                    color: chosen ? Qt.alpha(hue, 0.16) : "transparent"

                    Behavior on implicitWidth {
                        Anim {
                            type: Anim.DefaultSpatial
                        }
                    }

                    Behavior on color {
                        CAnim {}
                    }

                    HoverHandler {
                        id: tabHover
                    }

                    StateLayer {
                        radius: tab.radius
                        color: tab.chosen ? tab.hue : Colours.palette.m3onSurface
                        onClicked: Editor.page === tab.modelData.page ? Editor.back() : Editor.show(tab.modelData.page)
                    }

                    RowLayout {
                        id: tabContent

                        anchors.left: parent.left
                        anchors.leftMargin: Tokens.padding.small
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Tokens.spacing.small

                        ShapeIcon {
                            size: 36
                            bare: true
                            icon: tab.modelData.icon ?? ""
                            on: tab.chosen
                            hovered: tabHover.hovered && !tab.chosen
                            accent: tab.hue
                            ink: Editor.paint(tab.modelData.page ?? "", "on")
                            restInk: Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            visible: tab.chosen
                            text: tab.modelData.label ?? ""
                            color: tab.hue
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            visible: !tab.chosen && tab.modelData.count !== undefined
                            Layout.rightMargin: Tokens.spacing.extraSmall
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
