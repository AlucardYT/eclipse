import QtQuick
import Eclipse.Config
import qs.components
import qs.services

Item {
    id: root

    required property ScreenState screenState

    implicitWidth: icon.implicitHeight + Tokens.padding.small
    implicitHeight: icon.implicitHeight

    StateLayer {
        anchors.fill: undefined
        anchors.centerIn: parent
        implicitWidth: implicitHeight
        implicitHeight: icon.implicitHeight + Tokens.padding.small
        radius: Tokens.rounding.full
        pressAndHoldInterval: 600

        onClicked: root.screenState.session = !root.screenState.session
        onPressAndHold: {
            const cmd = "qs -c eclipse kill; sleep .2; eclipse shell -d; hyprctl reload";
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.exec_cmd(${JSON.stringify(cmd)})` : `exec ${cmd}`);
        }
    }

    MaterialIcon {
        id: icon

        anchors.centerIn: parent

        text: "power_settings_new"
        color: Colours.palette.m3error
        fontStyle: Tokens.font.icon.builders.small.weight(Font.Bold).build()
    }
}
