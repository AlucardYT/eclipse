pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.nexus.common

// Linha com rótulo e chips de escolha única (escala, rotação, tela)
ConnectedRect {
    id: root

    property string label
    property string subtext
    property var values: []
    property var labels: []
    property var current
    // valores que a tela não suporta: aparecem apagados e não clicam
    property var disabledValues: []
    signal picked(var value)

    Layout.fillWidth: true
    implicitHeight: chipCol.implicitHeight + Tokens.padding.medium * 2

    ColumnLayout {
        id: chipCol

        anchors.fill: parent
        anchors.margins: Tokens.padding.medium
        anchors.leftMargin: Tokens.padding.largeIncreased
        anchors.rightMargin: Tokens.padding.largeIncreased
        spacing: Tokens.spacing.small

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: root.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                visible: text
                text: root.subtext
                color: Colours.palette.m3outline
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }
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
                    readonly property bool off: root.disabledValues.includes(root.values[index])

                    implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                    implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                    radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                    color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer
                    opacity: off && !selected ? 0.38 : 1

                    StateLayer {
                        enabled: !chip.off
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
