pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import ".."
import qs.i18n
import qs.components.effects

Item {
    id: root

    required property HyprlandMonitor monitor
    readonly property var toplevels: OverviewState.getAllToplevels("")
    readonly property real cardWidth: 300
    readonly property real cardHeight: 180

    signal closeRequested

    Flickable {
        id: flickable
        anchors.fill: parent
        contentWidth: Math.max(width, grid.implicitWidth + Tokens.padding.large * 2)
        contentHeight: Math.max(height, grid.implicitHeight + Tokens.padding.large * 2)
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Item {
            id: container
            width: flickable.contentWidth
            height: flickable.contentHeight

            Grid {
                id: grid
                anchors.centerIn: parent
                columns: Math.max(1, Math.min(4, Math.floor((flickable.width - Tokens.padding.large * 2) / (root.cardWidth + Tokens.spacing.large))))
                spacing: Tokens.spacing.large

                Repeater {
                    model: root.toplevels

                    StyledRect {
                        id: itemCard
                        required property HyprlandToplevel modelData
                        required property int index

                        readonly property var ipc: this.modelData?.lastIpcObject ?? ({})
                        readonly property bool isFocused: Hypr.activeToplevel?.address === this.modelData?.address

                        implicitWidth: root.cardWidth
                        implicitHeight: root.cardHeight
                        radius: Tokens.rounding.large

                        color: hoverHandler.hovered ? Colours.layer(Colours.palette.m3surfaceContainerHigh, 1) : Colours.layer(Colours.palette.m3surfaceContainer, 0)
                        border.width: isFocused ? 2 : 1
                        border.color: isFocused ? Colours.palette.m3primary : (hoverHandler.hovered ? Colours.palette.m3outline : Colours.palette.m3outlineVariant)

                        scale: hoverHandler.hovered ? 1.02 : 1.0
                        Behavior on scale { Anim {} }
                        Behavior on color { CAnim {} }
                        Behavior on border.color { CAnim {} }

                        ClippingWrapperRectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            color: "transparent"
                            radius: Tokens.rounding.large

                            Item {
                                anchors.fill: parent

                                ScreencopyView {
                                    id: screencopy
                                    anchors.fill: parent
                                    captureSource: itemCard.modelData?.wayland ?? null
                                    live: true
                                    constraintSize.width: root.cardWidth
                                    constraintSize.height: root.cardHeight
                                    visible: captureSource !== null
                                }

                                StyledRect {
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    implicitHeight: Math.max(headerRow.implicitHeight, closeBtn.implicitHeight) + Tokens.padding.extraSmall * 2
                                    color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 1)
                                    opacity: hoverHandler.hovered || screencopy.captureSource === null ? 0.95 : 0.8

                                    Behavior on opacity { Anim {} }

                                    RowLayout {
                                        id: headerRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: Tokens.padding.small
                                        anchors.rightMargin: closeBtn.implicitWidth + Tokens.padding.small
                                        spacing: Tokens.spacing.small

                                        TintedIcon {
                                            tint: IconThemes.shellTint
                                            colour: IconThemes.tintColour
                                            saturation: IconThemes.shellSaturation
                                            asynchronous: true
                                            source: Icons.getAppIcon(itemCard.ipc.class || itemCard.ipc.initialClass || "", "image-missing")
                                            implicitSize: closeBtn.implicitHeight
                                        }

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: itemCard.modelData?.title || itemCard.ipc.class || Tr.tr("Window")
                                            font: Tokens.font.label.medium
                                            color: Colours.palette.m3onSurface
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                StyledRect {
                                    anchors.bottom: parent.bottom
                                    anchors.left: parent.left
                                    anchors.margins: Tokens.padding.small
                                    implicitWidth: wsText.implicitWidth + Tokens.padding.small * 2
                                    implicitHeight: wsText.implicitHeight + Tokens.padding.extraSmall * 2
                                    radius: Tokens.rounding.full
                                    color: itemCard.isFocused ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHighest
                                    opacity: 0.95

                                    StyledText {
                                        id: wsText
                                        anchors.centerIn: parent
                                        text: itemCard.modelData?.workspace?.name ?? Tr.tr("WS")
                                        font: Tokens.font.label.small
                                        color: itemCard.isFocused ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                                    }
                                }
                            }
                        }

                        StateLayer {
                            anchors.fill: parent
                            radius: Tokens.rounding.large
                            onClicked: {
                                OverviewState.focusWindow(itemCard.modelData, () => root.closeRequested());
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.MiddleButton
                            onClicked: OverviewState.closeWindow(itemCard.modelData)
                        }

                        IconButton {
                            id: closeBtn
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.topMargin: Tokens.padding.extraSmall
                            anchors.rightMargin: Tokens.padding.extraSmall
                            type: IconButton.Text
                            font: Tokens.font.icon.small
                            icon: "close"
                            onClicked: OverviewState.closeWindow(itemCard.modelData)
                        }

                        HoverHandler {
                            id: hoverHandler
                        }
                    }
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: Tokens.spacing.small
        visible: root.toplevels.length === 0

        MaterialIcon {
            text: "grid_view"
            fontStyle: Tokens.font.icon.extraLarge
            color: Colours.palette.m3onSurfaceVariant
            anchors.horizontalCenter: parent.horizontalCenter
        }

        StyledText {
            text: Tr.tr("No open windows")
            font: Tokens.font.body.medium
            color: Colours.palette.m3onSurfaceVariant
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
