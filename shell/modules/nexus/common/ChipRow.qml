pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services

ConnectedRect {
    id: root

    required property list<string> values
    required property list<string> labels
    required property string current
    property string label

    signal picked(value: string)

    Layout.fillWidth: true
    implicitHeight: chipColumn.implicitHeight + Tokens.padding.medium * 2

    ColumnLayout {
        id: chipColumn

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.small

        StyledText {
            Layout.fillWidth: true
            text: root.label
            font: Tokens.font.body.small
            elide: Text.ElideRight
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Repeater {
                model: root.labels

                delegate: StyledRect {
                    id: chip

                    required property string modelData
                    required property int index
                    readonly property bool selected: root.values[index] === root.current

                    implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                    implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                    radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                    color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                    Behavior on radius {
                        Anim {}
                    }

                    StateLayer {
                        radius: chip.radius
                        color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        onClicked: root.picked(root.values[chip.index])
                    }

                    StyledText {
                        id: chipText

                        anchors.centerIn: parent
                        text: chip.modelData
                        font: Tokens.font.body.small
                        color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                    }
                }
            }
        }
    }
}
