pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

GridLayout {
    id: root

    property string value: "bottom-center"

    signal picked(position: string)

    Layout.fillWidth: true
    Layout.margins: Tokens.padding.medium
    columns: 3
    rowSpacing: Tokens.spacing.small
    columnSpacing: Tokens.spacing.small

    Repeater {
        model: ["top-left", "top-center", "top-right", "middle-left", "middle-center", "middle-right", "bottom-left", "bottom-center", "bottom-right"]

        StyledRect {
            id: cell

            required property string modelData
            readonly property bool chosen: root.value === modelData

            Layout.fillWidth: true
            implicitHeight: 34
            radius: Tokens.rounding.small
            color: chosen ? Colours.palette.m3primary : Colours.palette.m3surfaceContainerHighest

            StateLayer {
                radius: cell.radius
                onClicked: root.picked(cell.modelData)
            }
        }
    }
}
