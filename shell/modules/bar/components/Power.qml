import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property ScreenState screenState

    implicitWidth: icon.implicitHeight + Tokens.padding.small
    implicitHeight: icon.implicitHeight

    StateLayer {
        // Cursed workaround to make the height larger than the parent
        anchors.fill: undefined
        anchors.centerIn: parent
        implicitWidth: implicitHeight
        implicitHeight: icon.implicitHeight + Tokens.padding.small
        radius: Tokens.rounding.full
        onClicked: root.screenState.session = !root.screenState.session
        // segurar: recarrega o Hyprland e reinicia o shell. Roda pelo Hyprland (exec_cmd)
        // para o comando sobreviver ao shell sendo encerrado.
        pressAndHoldInterval: 600
        onPressAndHold: {
            // recarregar o Hyprland por último: antes, o comando morria no reload e o shell não voltava
            const cmd = "qs -c caelestia kill; sleep .2; caelestia shell -d; hyprctl reload";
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
