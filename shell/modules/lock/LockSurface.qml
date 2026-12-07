pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.images
import qs.services

WlSessionLockSurface {
    id: root

    required property WlSessionLock lock
    required property Pam pam

    readonly property alias unlocking: unlockAnim.running
    readonly property real lockHeight: Math.min(root.screen?.width ?? 0, root.screen?.height ?? 0)
    readonly property bool fade: ShellExtras.lockTransition === "fade"
    readonly property bool isPortrait: (root.screen?.width ?? 0) < (root.screen?.height ?? 0)

    contentItem.Config.screen: screen.name
    contentItem.Tokens.screen: screen.name

    color: "transparent"

    Connections {
        target: root.lock

        function onUnlock(): void {
            if (root.fade)
                fadeOutAnim.start();
            else
                unlockAnim.start();
        }
    }

    SequentialAnimation {
        id: unlockAnim

        ParallelAnimation {
            Anim {
                target: lockContent
                properties: "implicitWidth,implicitHeight"
                to: lockContent.size
            }
            Anim {
                target: lockBg
                property: "radius"
                to: lockContent.radius
            }
            Anim {
                target: content
                property: "scale"
                to: 0
            }
            Anim {
                target: content
                property: "opacity"
                to: 0
                type: Anim.StandardSmall
            }
            Anim {
                target: lockIcon
                property: "opacity"
                to: 1
                type: Anim.StandardLarge
            }
            Anim {
                target: background
                property: "opacity"
                to: 0
                type: Anim.StandardLarge
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: Tokens.anim.durations.small
                }
                Anim {
                    type: Anim.Standard
                    target: lockContent
                    property: "opacity"
                    to: 0
                }
            }
        }
        PropertyAction {
            target: root.lock
            property: "locked"
            value: false
        }
    }

    SequentialAnimation {
        id: fadeOutAnim

        ParallelAnimation {
            Anim {
                target: lockContent
                property: "opacity"
                to: 0
                type: Anim.StandardSmall
            }
            Anim {
                target: lockContent
                property: "scale"
                to: 0.94
                type: Anim.StandardSmall
            }
            Anim {
                target: background
                property: "opacity"
                to: 0
                type: Anim.Standard
            }
        }
        PropertyAction {
            target: root.lock
            property: "locked"
            value: false
        }
    }

    SequentialAnimation {
        id: fadeInAnim

        running: root.fade

        ParallelAnimation {
            Anim {
                target: background
                property: "opacity"
                to: 1
                type: Anim.StandardLarge
            }
            Anim {
                target: lockContent
                property: "scale"
                to: 1
                type: Anim.DefaultSpatial
            }
            Anim {
                target: content
                property: "opacity"
                to: 1
                type: Anim.DefaultEffects
            }
        }
    }

    ParallelAnimation {
        id: initAnim

        running: !root.fade

        Anim {
            target: background
            property: "opacity"
            to: 1
            type: Anim.StandardLarge
        }
        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: lockContent
                    property: "scale"
                    to: 1
                    type: Anim.FastSpatial
                }
                Anim {
                    target: lockContent
                    property: "rotation"
                    to: 360
                    duration: Tokens.anim.durations.expressiveFastSpatial
                    easing: Tokens.anim.standardAccel
                }
            }
            ParallelAnimation {
                Anim {
                    target: lockIcon
                    property: "rotation"
                    to: 360
                    easing: Tokens.anim.standardDecel
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: lockIcon
                    property: "opacity"
                    to: 0
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: content
                    property: "opacity"
                    to: 1
                }
                Anim {
                    target: content
                    property: "scale"
                    to: 1
                }
                Anim {
                    target: lockBg
                    property: "radius"
                    to: lockContent.Tokens.rounding.extraLarge * 1.5
                }
                Anim {
                    target: lockContent
                    property: "implicitWidth"
                    to: root.isPortrait ? lockContent.lockShort : lockContent.lockLong
                }
                Anim {
                    target: lockContent
                    property: "implicitHeight"
                    to: root.isPortrait ? lockContent.lockLong : lockContent.lockShort
                }
            }
        }
    }

    Item {
        id: background

        anchors.fill: parent
        opacity: 0

        layer.enabled: true
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blurEnabled: ShellExtras.lockBlur > 0
            blur: ShellExtras.lockBlur
            blurMax: 64
            blurMultiplier: 1
            saturation: ShellExtras.lockSaturation
        }

        Loader {
            anchors.fill: parent
            sourceComponent: Config.lock.useWallpaper ? wallpaperBackground : screencopyBackground
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: ShellExtras.lockDim
        }
    }

    Component {
        id: screencopyBackground

        ScreencopyView {
            captureSource: root.screen
        }
    }

    Component {
        id: wallpaperBackground

        CachingImage {
            path: Wallpapers.current
        }
    }

    Item {
        id: lockContent

        readonly property int size: lockIcon.implicitHeight + Tokens.padding.large * 4
        readonly property int radius: size / 4 * Tokens.rounding.scale

        readonly property real sizeScale: ShellExtras.lockSize
        readonly property real lockLong: root.lockHeight * Tokens.sizes.lock.heightMult * Tokens.sizes.lock.ratio * sizeScale
        readonly property real lockShort: root.lockHeight * Tokens.sizes.lock.heightMult * sizeScale

        anchors.centerIn: parent
        implicitWidth: root.fade ? (root.isPortrait ? lockShort : lockLong) : size
        implicitHeight: root.fade ? (root.isPortrait ? lockLong : lockShort) : size

        visible: Config.lock.enabled
        rotation: root.fade ? 0 : 180
        scale: root.fade ? 0.94 : 0

        StyledRect {
            id: lockBg

            anchors.fill: parent
            color: Colours.palette.m3surface
            radius: root.fade ? Tokens.rounding.extraLarge * 1.5 : parent.radius
            opacity: (Colours.transparency.enabled ? Colours.transparency.base : 1) * ShellExtras.lockFrameOpacity

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 15
                shadowColor: Qt.alpha(Colours.palette.m3shadow, 0.7)
            }
        }

        MaterialIcon {
            id: lockIcon

            anchors.centerIn: parent
            text: "lock"
            opacity: root.fade ? 0 : 1
            fontStyle: Tokens.font.icon.builders.extraLarge.scale(4).weight(Font.Bold).build()
            rotation: 180
        }

        Content {
            id: content

            isPortrait: root.isPortrait
            lockHeight: root.lockHeight * lockContent.sizeScale

            anchors.centerIn: parent
            width: (root.isPortrait ? lockContent.lockShort : lockContent.lockLong) - Tokens.padding.extraLargeIncreased
            height: (root.isPortrait ? lockContent.lockLong : lockContent.lockShort) - Tokens.padding.extraLargeIncreased

            lock: root
            opacity: 0
            scale: root.fade ? 1 : 0
        }
    }

    Row {
        anchors.top: lockContent.bottom
        anchors.topMargin: Tokens.spacing.extraLarge
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Tokens.spacing.large
        visible: Config.lock.enabled && GlobalConfig.lock.enableSessionControls && !ShellExtras.lockResources
        opacity: content.opacity

        Repeater {
            model: Config.session.buttons

            IconButton {
                required property var modelData

                implicitWidth: 64
                implicitHeight: 64
                radius: pressed ? Tokens.rounding.medium : Tokens.rounding.full
                icon: modelData.icon
                inactiveColour: activeFocus ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer
                inactiveOnColour: activeFocus ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                font: Tokens.font.icon.builders.large.build()
                onClicked: {
                    const command = modelData.command;
                    if (SessionManager.exec(command) || command.length === 0)
                        return;
                    const shellOp = command.some(arg => arg.includes(" ") || ["&&", "||", ";", "|", ">", "<"].includes(arg));
                    Quickshell.execDetached(shellOp || command.length === 1 ? ["sh", "-c", command.join(" ")] : command);
                }
            }
        }
    }
}
