pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

StyledRect {
    id: root

    readonly property var info: ({
            estilo: {
                icon: "palette",
                label: Tr.tr("Style")
            },
            papel: {
                icon: "wallpaper",
                label: Tr.tr("Wallpaper")
            },
            widgets: {
                icon: "widgets",
                label: Tr.tr("Widgets")
            },
            barra: {
                icon: "side_navigation",
                label: Tr.tr("Bar")
            },
            dock: {
                icon: "dock_to_bottom",
                label: Tr.tr("Dock")
            }
        })

    property bool compact: false

    property Item tabSelected: null

    implicitWidth: row.implicitWidth + Tokens.padding.small * 2
    implicitHeight: 60
    radius: Tokens.rounding.full
    color: Colours.palette.m3surfaceContainer
    border.width: 1
    border.color: Colours.palette.m3outlineVariant

    StyledRect {
        visible: !!root.tabSelected
        x: row.x + (root.tabSelected?.x ?? 0)
        y: row.y + (root.tabSelected?.y ?? 0)
        width: root.tabSelected?.width ?? 0
        height: root.tabSelected?.height ?? 0
        radius: Tokens.rounding.full
        color: Colours.palette.m3secondaryContainer

        Behavior on x {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        Behavior on width {
            Anim {
                type: Anim.DefaultSpatial
            }
        }
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: Editor.sections

            StyledRect {
                id: tab

                required property string modelData
                readonly property bool chosen: Editor.secao === modelData

                implicitHeight: 48
                implicitWidth: tabContent.implicitWidth + Tokens.padding.large * 2
                radius: Tokens.rounding.full
                color: "transparent"
                onChosenChanged: if (chosen)
                    root.tabSelected = tab
                Component.onCompleted: if (chosen)
                    root.tabSelected = tab

                StateLayer {
                    color: tab.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    onClicked: {
                        Editor.secao = tab.modelData;
                        Editor.panelOpen = true;
                    }
                }

                RowLayout {
                    id: tabContent

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: root.info[tab.modelData].icon
                        color: tab.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        fill: tab.chosen ? 1 : 0
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        visible: !root.compact || tab.chosen
                        text: root.info[tab.modelData].label
                        color: tab.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.large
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

        IconButton {
            icon: "settings"
            type: IconButton.Text
            onClicked: {
                Editor.fechar();
                Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "open"]);
            }
        }

        IconTextButton {
            Layout.rightMargin: Tokens.padding.small
            icon: "check"
            text: Tr.tr("Done")
            type: IconTextButton.Filled
            onClicked: Editor.fechar()
        }
    }
}
