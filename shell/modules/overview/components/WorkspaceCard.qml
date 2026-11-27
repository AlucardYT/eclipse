pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import ".."
import qs.i18n

Item {
    id: root

    required property HyprlandWorkspace modelData
    required property HyprlandMonitor monitor
    required property int index
    property int cardIndex: index
    property real baseWidth: 420
    property real baseHeight: baseWidth * (9 / 16)

    readonly property bool isFocused: Hypr.focusedWorkspace?.id === modelData?.id
    readonly property bool isActiveOnMonitor: monitor?.activeWorkspace?.id === modelData?.id
    readonly property bool isSelected: OverviewState.selectedCardIndex === cardIndex
    readonly property var toplevels: OverviewState.getToplevelsForWorkspace(modelData?.id ?? 0)

    signal clicked

    implicitWidth: baseWidth
    implicitHeight: header.implicitHeight + Tokens.padding.extraSmall * 2 + baseHeight

    scale: hoverHandler.hovered || isSelected ? 1.03 : (isFocused ? 1.01 : 1.0)
    Behavior on scale { Anim {} }

    DropArea {
        id: dropArea
        anchors.fill: parent
        onDropped: drop => {
            if (drop.source && modelData) {
                OverviewState.moveWindowToWorkspace(drop.source, modelData.id);
            }
        }
    }

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.extraSmall
        implicitHeight: Math.max(leftRow.implicitHeight, countRow.implicitHeight)

        Row {
            id: leftRow
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.spacing.small

            StyledRect {
                id: badge
                implicitWidth: Math.max(implicitHeight, badgeText.implicitWidth + Tokens.padding.small)
                implicitHeight: badgeText.implicitHeight + Tokens.padding.extraSmall * 2
                radius: Tokens.rounding.full
                color: root.isFocused ? Colours.palette.m3primary : Colours.palette.m3surfaceContainerHigh
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    id: badgeText
                    anchors.centerIn: parent
                    text: root.modelData?.id ?? ""
                    font: Tokens.font.label.builders.small.weight(Font.Bold).build()
                    color: root.isFocused ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                }
            }

            StyledText {
                width: Math.max(0, Math.min(implicitWidth, header.width - badge.width - (statusPill.visible ? statusPill.width + leftRow.spacing : 0) - countRow.width - leftRow.spacing * 2))
                text: root.modelData?.name ?? Tr.trCtx("Área de trabalho", "workspace")
                font: Tokens.font.title.small
                color: root.isFocused ? Colours.palette.m3primary : Colours.palette.m3onSurface
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledRect {
                id: statusPill
                implicitWidth: statusText.implicitWidth + Tokens.padding.small * 2
                implicitHeight: statusText.implicitHeight + Tokens.padding.extraSmall
                radius: Tokens.rounding.full
                visible: root.isFocused || root.isActiveOnMonitor
                color: root.isFocused ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh
                border.width: 1
                border.color: root.isFocused ? Colours.palette.m3primary : Colours.palette.m3outlineVariant
                anchors.verticalCenter: parent.verticalCenter

                StyledText {
                    id: statusText
                    anchors.centerIn: parent
                    text: root.isFocused ? Tr.tr("Em foco") : Tr.tr("Ativo")
                    font: Tokens.font.label.builders.small.weight(Font.Bold).build()
                    color: root.isFocused ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                }
            }
        }

        Row {
            id: countRow
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.spacing.extraSmall

            StyledText {
                text: root.toplevels.length
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }

            MaterialIcon {
                text: "filter_none"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3onSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    // Main Card Body (16:9 Screen Preview Area) with rounded clipping
    StyledRect {
        id: cardBody

        anchors.top: header.bottom
        anchors.topMargin: Tokens.padding.extraSmall
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.baseHeight
        radius: Tokens.rounding.large

        color: Colours.layer(Colours.palette.m3surfaceContainer, 0)
        border.width: root.isFocused ? 2 : (hoverHandler.hovered || root.isSelected || dropArea.containsDrag ? 1.5 : 1)
        border.color: root.isFocused
            ? Colours.palette.m3primary
            : (dropArea.containsDrag ? Colours.palette.m3tertiary : (hoverHandler.hovered || root.isSelected ? Colours.palette.m3outline : Colours.palette.m3outlineVariant))

        Behavior on border.color { CAnim {} }
        Behavior on border.width { Anim {} }

        StateLayer {
            id: stateLayer
            anchors.fill: parent
            radius: Tokens.rounding.large
            onClicked: root.clicked()
        }

        // Curved Content Wrapper
        ClippingWrapperRectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: "transparent"
            radius: Tokens.rounding.large

            Item {
                anchors.fill: parent

                // Wallpaper preview inside desktop card
                Image {
                    id: wallPreview
                    anchors.fill: parent
                    source: Wallpapers.current ? `file://${Wallpapers.current}` : ""
                    fillMode: Image.PreserveAspectCrop
                    opacity: 0.35
                    asynchronous: true
                    // Sem isso cada card decodifica o wallpaper inteiro (6000×2456 ≈ 60 MB)
                    sourceSize.width: 960
                }

                // Miniature windows viewport
                Item {
                    id: innerViewport
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.extraSmall

                    Repeater {
                        model: root.toplevels

                        MiniWindow {
                            monitor: root.monitor
                            cardWidth: innerViewport.width
                            cardHeight: innerViewport.height
                        }
                    }
                }
            }
        }

        HoverHandler {
            id: hoverHandler
        }
    }
}
