import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services

ColumnLayout {
    id: root

    property alias value: fader.value
    property alias from: fader.from
    property alias to: fader.to
    property alias step: fader.step
    property alias bipolar: fader.bipolar
    property alias icon: fader.icon
    property alias image: fader.image
    property bool active: true
    property string label
    property string readout
    property string toggleIcon: active ? "volume_up" : "volume_off"
    property bool toggleable: true
    property bool checked: active

    signal moved(real v)
    signal toggled

    spacing: Tokens.spacing.small

    StyledText {
        Layout.alignment: Qt.AlignHCenter
        text: root.readout
        font: Tokens.font.label.large
        color: root.active ? Colours.palette.m3primary : Colours.palette.m3outline
    }

    Fader {
        id: fader

        Layout.alignment: Qt.AlignHCenter
        Layout.fillHeight: true
        active: root.active
        onMoved: v => root.moved(v)
    }

    StyledText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.label
        elide: Text.ElideRight
        font: Tokens.font.label.medium
        color: Colours.palette.m3onSurfaceVariant
    }

    IconButton {
        Layout.alignment: Qt.AlignHCenter
        visible: root.toggleable
        icon: root.toggleIcon
        type: IconButton.Filled
        isToggle: true
        checked: root.checked
        onClicked: root.toggled()
    }
}
