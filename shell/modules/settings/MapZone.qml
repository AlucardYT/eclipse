import QtQuick
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    property string label
    property string icon
    property real labelX
    property real labelY
    property bool dashed: true
    readonly property real labelWidth: chip.implicitWidth
    readonly property real labelHeight: chip.implicitHeight
    readonly property bool hovered: area.containsMouse || chipArea.containsMouse

    signal picked

    StyledRect {
        anchors.fill: parent
        visible: root.dashed
        radius: Tokens.rounding.small
        color: root.hovered ? Qt.alpha(Colours.palette.m3primary, 0.22) : "transparent"
        border.width: root.hovered ? 2 : 0
        border.color: Colours.palette.m3primary

        Behavior on color {
            CAnim {}
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        enabled: root.dashed
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
    }

    StyledRect {
        id: chip

        visible: root.label !== ""
        x: root.labelX
        y: root.labelY
        z: 1
        implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 28
        radius: Tokens.rounding.full
        color: root.hovered ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3surface, 0.85)

        Behavior on color {
            CAnim {}
        }

        Row {
            id: row

            anchors.centerIn: parent
            spacing: 6

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon
                fontStyle: Tokens.font.icon.small
                color: root.hovered ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                font: Tokens.font.label.large
                color: root.hovered ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
            }
        }

        MouseArea {
            id: chipArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.picked()
        }
    }
}
