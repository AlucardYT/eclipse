pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import ".."
import qs.i18n

Item {
    id: root

    required property HyprlandMonitor monitor
    signal closeRequested

    readonly property var specialWorkspaces: OverviewState.getSpecialWorkspaces()
    readonly property real cardWidth: 420
    readonly property real cardSpacing: Tokens.spacing.large
    readonly property real sidePadding: Math.max(Tokens.padding.large, (root.width - cardWidth) / 2)

    implicitWidth: parent.width
    implicitHeight: 360

    Flickable {
        id: flickable
        anchors.fill: parent
        contentWidth: row.implicitWidth + root.sidePadding * 2
        contentHeight: height
        clip: false
        boundsBehavior: Flickable.StopAtBounds
        visible: root.specialWorkspaces.length > 0

        Behavior on contentX {
            NumberAnimation {
                duration: 250 * Sunrice.motion.spatialScale
                easing.type: Easing.OutCubic
            }
        }

        Item {
            id: container
            width: flickable.contentWidth
            height: flickable.height

            Row {
                id: row
                x: root.sidePadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.cardSpacing

                Repeater {
                    model: root.specialWorkspaces

                    WorkspaceCard {
                        baseWidth: root.cardWidth
                        monitor: root.monitor

                        onClicked: {
                            OverviewState.toggleSpecialWorkspace(modelData.name, () => root.closeRequested());
                        }
                    }
                }
            }
        }
    }

    // Empty State if no scratchpads exist
    Column {
        anchors.centerIn: parent
        spacing: Tokens.spacing.medium
        visible: root.specialWorkspaces.length === 0

        StyledRect {
            implicitWidth: emptyIcon.implicitHeight + Tokens.padding.large * 2
            implicitHeight: implicitWidth
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh
            anchors.horizontalCenter: parent.horizontalCenter

            MaterialIcon {
                id: emptyIcon
                anchors.centerIn: parent
                text: "view_compact"
                fontStyle: Tokens.font.icon.extraLarge
                color: Colours.palette.m3onSurfaceVariant
            }
        }

        StyledText {
            text: Tr.tr("Nenhum scratchpad ativo")
            font: Tokens.font.title.medium
            color: Colours.palette.m3onSurface
            anchors.horizontalCenter: parent.horizontalCenter
        }

        StyledText {
            text: Tr.tr("Use áreas de trabalho 'special:<nome>' para gerenciar janelas scratchpad em segundo plano")
            width: Math.min(implicitWidth, root.width - Tokens.padding.large * 2)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            font: Tokens.font.body.small
            color: Colours.palette.m3onSurfaceVariant
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
