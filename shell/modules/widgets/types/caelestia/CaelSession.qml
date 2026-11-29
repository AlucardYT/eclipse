import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components.controls
import qs.services

CaelCard {
    id: root

    property string armed: ""

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: row.implicitHeight + Tokens.padding.large * 2
    radius: Tokens.rounding.full

    Timer {
        id: disarm

        interval: 3000
        onTriggered: root.armed = ""
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small

        IconButton {
            type: IconButton.Tonal
            icon: "lock"
            isRound: true
            shapeMorph: true
            onClicked: Quickshell.execDetached(["loginctl", "lock-session"])
        }

        Repeater {
            model: Config.session.buttons.filter(b => b.key !== "hibernate")

            IconButton {
                id: bt

                required property var modelData
                readonly property bool armedHere: root.armed === modelData.key

                type: IconButton.Tonal
                icon: modelData.icon
                isRound: true
                shapeMorph: true
                inactiveColour: armedHere ? Colours.palette.m3error : Colours.palette.m3secondaryContainer
                inactiveOnColour: armedHere ? Colours.palette.m3onError : Colours.palette.m3onSecondaryContainer
                onClicked: {
                    if (!armedHere) {
                        root.armed = modelData.key;
                        disarm.restart();
                        return;
                    }
                    root.armed = "";
                    if (!SessionManager.exec(modelData.command))
                        Quickshell.execDetached(modelData.command);
                }
            }
        }
    }
}
