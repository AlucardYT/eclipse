pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

GridLayout {
    id: root

    property string value
    property bool compact
    property var edges: ["left", "top", "right", "bottom"]

    signal picked(edge: string)

    Layout.fillWidth: true
    Layout.margins: Tokens.padding.medium
    columns: edges.length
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
        ].filter(e => root.edges.includes(e.id))

        StyledRect {
            id: side

            required property var modelData
            readonly property bool selected: root.value === modelData.id
            readonly property bool vertical: modelData.id === "left" || modelData.id === "right"

            Layout.fillWidth: true
            implicitHeight: 84
            radius: Tokens.rounding.large
            color: selected ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHighest

            StateLayer {
                onClicked: root.picked(side.modelData.id)
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tokens.padding.small
                spacing: Tokens.spacing.extraSmall

                StyledRect {
                    id: screen

                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 60
                    implicitHeight: 38
                    radius: Tokens.rounding.small
                    color: Colours.palette.m3surfaceContainerLowest
                    border.width: 1
                    border.color: Colours.palette.m3outlineVariant

                    StyledRect {
                        readonly property real along: root.compact ? 0.45 : 1
                        width: side.vertical ? 6 : (screen.width - 6) * along
                        height: side.vertical ? (screen.height - 6) * along : 6
                        x: side.modelData.id === "right" ? screen.width - width - 3 : side.vertical ? 3 : (screen.width - width) / 2
                        y: side.modelData.id === "bottom" ? screen.height - height - 3 : side.vertical ? (screen.height - height) / 2 : 3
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
