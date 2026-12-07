import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services

Loader {
    id: root

    required property ShellScreen screen
    property Item wallpaper
    readonly property int barZone: Visibilities.barFor(screen.name)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + Math.max(Tokens.padding.small, Config.border.thickness))
    readonly property int baseMargin: Tokens.padding.large * 2

    asynchronous: true

    anchors.margins: baseMargin
    anchors.leftMargin: Config.bar.position === "left" ? baseMargin + barZone : baseMargin
    anchors.rightMargin: Config.bar.position === "right" ? baseMargin + barZone : baseMargin
    anchors.topMargin: Config.bar.position === "top" ? baseMargin + barZone : baseMargin
    anchors.bottomMargin: Config.bar.position === "bottom" ? baseMargin + barZone : baseMargin

    anchors.horizontalCenterOffset: {
        if (Config.bar.position === "left") return barZone / 2;
        if (Config.bar.position === "right") return -barZone / 2;
        return 0;
    }
    anchors.verticalCenterOffset: {
        if (Config.bar.position === "top") return barZone / 2;
        if (Config.bar.position === "bottom") return -barZone / 2;
        return 0;
    }

    state: Config.background.desktopLyrics.position
    states: [
        State {
            name: "top-left"

            AnchorChanges {
                target: root
                anchors.top: parent.top
                anchors.left: parent.left
            }
        },
        State {
            name: "top-center"

            AnchorChanges {
                target: root
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
            }
        },
        State {
            name: "top-right"

            AnchorChanges {
                target: root
                anchors.top: parent.top
                anchors.right: parent.right
            }
        },
        State {
            name: "middle-left"

            AnchorChanges {
                target: root
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
            }
        },
        State {
            name: "middle-center"

            AnchorChanges {
                target: root
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        },
        State {
            name: "middle-right"

            AnchorChanges {
                target: root
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
            }
        },
        State {
            name: "bottom-left"

            AnchorChanges {
                target: root
                anchors.bottom: parent.bottom
                anchors.left: parent.left
            }
        },
        State {
            name: "bottom-center"

            AnchorChanges {
                target: root
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
            }
        },
        State {
            name: "bottom-right"

            AnchorChanges {
                target: root
                anchors.bottom: parent.bottom
                anchors.right: parent.right
            }
        }
    ]

    transitions: Transition {
        AnchorAnim {}
    }

    sourceComponent: DesktopLyrics {
        cfg: Elements.lyricsConfig()
        screen: root.screen
        wallpaper: root.wallpaper
        absX: root.x
        absY: root.y
    }
}
