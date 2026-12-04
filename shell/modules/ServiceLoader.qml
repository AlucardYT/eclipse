import QtQuick
import Quickshell
import Eclipse.Config
import qs.services

Scope {
    Component.onCompleted: {

        Features;
        Settings;
        IdleInhibitor;
        GameMode;
        Notifs;
        Players;
        Presets;
        Brightness;
        Weather.reload();

        if (GlobalConfig.utilities.vpn.enabled)
            VPN;
    }
}
