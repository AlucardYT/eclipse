import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services

StyledSwitch {
    id: root

    property bool showDelete: false
    property var configNode
    property string propertyName: ""

    property string subtext
    property alias first: bg.first
    property alias last: bg.last
    readonly property alias bg: bg

    signal deleted()

    Layout.fillWidth: true

    horizontalPadding: Tokens.padding.largeIncreased
    verticalPadding: Tokens.padding.medium
    font: Tokens.font.body.small

    implicitWidth: implicitContentWidth + implicitIndicatorWidth + horizontalPadding * 2
    implicitHeight: Math.max(implicitContentHeight, implicitIndicatorHeight) + verticalPadding * 2
    cLayer: 2

    indicator.anchors.verticalCenter: verticalCenter
    indicator.anchors.right: right
    indicator.anchors.rightMargin: root.horizontalPadding

    background: ConnectedRect {
        id: bg

        StateLayer {
            id: stateLayer

            disabled: root.disabled
            manualPressOverride: root.pressed
        }
    }

    contentItem: Item {
        anchors.left: parent.left
        anchors.right: root.indicator.left
        anchors.leftMargin: root.horizontalPadding
        anchors.rightMargin: Tokens.spacing.medium

        implicitWidth: Math.max(label.implicitWidth, subtextLabel.implicitWidth)
        implicitHeight: column.implicitHeight

        Column {
            id: column

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            RowLayout {
                width: parent.width
                spacing: Tokens.spacing.small

                StyledText {
                    id: label
                    text: root.text
                    font: root.font
                    elide: Text.ElideRight
                    Layout.maximumWidth: parent.width - (delBtn.visible ? delBtn.implicitWidth + parent.spacing : 0)
                }

                Loader {
                    id: delBtn
                    active: root.showDelete
                    visible: active
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: IconButton {
                        icon: "delete"
                        type: IconButton.Text
                        font: Tokens.font.icon.small
                        onClicked: root.deleted()
                    }
                }

                Loader {
                    active: !!root.configNode && root.propertyName !== ""
                    visible: active && !!item && item.visible
                    Layout.alignment: Qt.AlignVCenter
                    sourceComponent: PerMonitorStatusChip {
                        configNode: root.configNode
                        propertyName: root.propertyName
                    }
                }

                Item {
                    Layout.fillWidth: true
                }
            }

            StyledText {
                id: subtextLabel

                anchors.left: parent.left
                anchors.right: parent.right

                visible: root.subtext
                text: root.subtext
                color: Colours.palette.m3outline
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }
        }
    }

    onPressed: stateLayer.press(stateLayer.mouseX, stateLayer.mouseY)
}
