pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.emojikb as Emoji

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState

    readonly property bool shouldBeActive: Features.on("cheatsheet") && Cheatsheet.open && Cheatsheet.screenName === screen.name
    property real offsetScale: shouldBeActive ? 0 : 1

    clip: Config.bar.position === "bottom"
    visible: offsetScale < 1
    anchors.bottomMargin: (Config.bar.position === "bottom" ? 0 : -implicitHeight - 5) * offsetScale
    height: Config.bar.position === "bottom" ? implicitHeight * (1 - offsetScale) : implicitHeight
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Connections {
        target: root.screenState

        function onLauncherChanged(): void {
            if (root.screenState.launcher && root.shouldBeActive)
                Cheatsheet.open = false;
        }
    }

    Connections {
        target: Emoji.EmojiKb

        function onOpenChanged(): void {
            if (Emoji.EmojiKb.open && root.shouldBeActive)
                Cheatsheet.open = false;
        }
    }

    Loader {
        id: content

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            screen: root.screen
            active: root.shouldBeActive
        }
    }
}
