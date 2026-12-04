pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services

Scope {
    id: root

    Variants {
        model: Screens.screens

        Scope {
            id: scope

            required property ShellScreen modelData
            readonly property bool here: SettingsUi.open && (SettingsUi.screenName === "" || SettingsUi.screenName === modelData.name)
            property real reveal: here ? 1 : 0

            Behavior on reveal {
                Anim {
                    type: scope.here ? Anim.DefaultSpatial : Anim.FastEffects
                }
            }

            LazyLoader {
                active: scope.here || scope.reveal > 0

                StyledWindow {
                    id: win

                    screen: scope.modelData
                    name: "settings"
                    WlrLayershell.layer: WlrLayer.Overlay
                    WlrLayershell.keyboardFocus: scope.here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                    anchors.top: true
                    anchors.bottom: true
                    anchors.right: true
                    anchors.left: true

                    MouseArea {
                        anchors.fill: parent
                        onClicked: SettingsUi.close()
                    }

                    SettingsPanel {
                        anchors.fill: parent
                        anchors.margins: Config.border.thickness + Tokens.padding.small
                        screen: win.screen
                        opacity: scope.reveal
                        scale: 0.97 + 0.03 * scope.reveal
                    }
                }
            }
        }
    }
}
