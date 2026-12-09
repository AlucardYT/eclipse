import QtQuick
import Eclipse.Config
import qs.components
import qs.services

// A small pill that jumps to a part of the page; it fills in while that part is on screen.
StyledRect {
    id: root

    property string icon
    property string text
    property bool active

    signal clicked

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: 34
    radius: Tokens.rounding.full
    color: active ? SettingsUi.accent : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.75)
    border.width: active ? 0 : 1
    border.color: Qt.alpha(SettingsUi.accent, 0.25)

    Behavior on color {
        CAnim {}
    }

    StateLayer {
        radius: root.radius
        color: root.active ? SettingsUi.onAccent : Colours.palette.m3onSurface
        onClicked: root.clicked()
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            text: root.icon
            fill: root.active ? 1 : 0
            fontStyle: Tokens.font.icon.small
            color: root.active ? SettingsUi.onAccent : SettingsUi.accent
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            font: Tokens.font.label.large
            color: root.active ? SettingsUi.onAccent : Colours.palette.m3onSurfaceVariant
        }
    }
}
