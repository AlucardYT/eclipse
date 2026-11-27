pragma ComponentBehavior: Bound

import QtQuick
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import ".."
import qs.i18n

Item {
    id: root

    signal closeRequested

    implicitWidth: parent.width
    implicitHeight: segmentedNav.implicitHeight + Tokens.padding.large * 2

    // Centered Segmented Navigation Tabs
    SegmentedNav {
        id: segmentedNav
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Tokens.padding.large
    }

    // Top Right Close Pill Button
    StyledRect {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        implicitWidth: closeRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: closeRow.implicitHeight + Tokens.padding.extraSmall * 2
        radius: Tokens.rounding.full
        color: Colours.layer(Colours.palette.m3surfaceContainerHigh, 0)
        border.width: 1
        border.color: Colours.palette.m3outlineVariant

        Row {
            id: closeRow
            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            KeyHint {
                text: Tr.tr("Esc")
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: Tr.tr("Fechar")
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        StateLayer {
            anchors.fill: parent
            radius: Tokens.rounding.full
            onClicked: root.closeRequested()
        }
    }
}
