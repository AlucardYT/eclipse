import QtQuick
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.bar as Bar
import qs.modules.dashboard as Dashboard
import qs.modules.launcher as Launcher
import qs.modules.notifications as Notifications
import qs.modules.osd as Osd
import qs.modules.session as Session
import qs.modules.sidebar as Sidebar
import qs.modules.utilities as Utilities
import qs.modules.dock as Dock
import qs.modules.bar.popouts as BarPopouts
import qs.modules.utilities.toasts as Toasts
import qs.modules.recordbar as RecordBar
import qs.modules.emojikb as EmojiKb
import qs.modules.cheatsheet as Cheatsheet
import qs.modules.musicisland as MusicIsland
import qs.modules.assistant as Assistente

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property Bar.BarWrapper bar
    required property real borderThickness

    readonly property alias osd: osd
    readonly property alias osdWrapper: osdWrapper
    readonly property alias notifications: notifications
    readonly property alias session: session
    readonly property alias sessionWrapper: sessionWrapper
    readonly property alias launcher: launcher
    readonly property alias dashboard: dashboard
    readonly property alias dock: dock
    readonly property alias popouts: popoutsWrapper.content
    readonly property alias popoutsWrapper: popoutsWrapper
    readonly property alias utilities: utilities
    readonly property alias toasts: toasts
    readonly property alias recordBar: recordBar
    readonly property alias emojiKb: emojiKb
    readonly property alias cheatsheet: cheatsheet
    readonly property alias musicIsland: musicIsland
    readonly property alias sidebar: sidebar
    readonly property alias workspaceOverview: workspaceOverview
    readonly property alias assistant: assistant

    readonly property real leftMargin: anchors.leftMargin
    readonly property real rightMargin: anchors.rightMargin
    readonly property real topMargin: anchors.topMargin
    readonly property real bottomMargin: anchors.bottomMargin

    Config.screen: screen.name
    anchors.fill: parent
    anchors.leftMargin: (Config.bar.position === "left" ? screenState.assistantShift + bar.implicitWidth + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge * 2 : 0) : borderThickness + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0))
    anchors.rightMargin: (Config.bar.position === "right" ? bar.implicitWidth + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge * 2 : 0) : borderThickness + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0))
    anchors.topMargin: (Config.bar.position === "top" ? bar.implicitHeight + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge * 2 : 0) : borderThickness + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0))
    anchors.bottomMargin: (Config.bar.position === "bottom" ? bar.implicitHeight + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge * 2 : 0) : borderThickness + (GlobalConfig.appearance.islands ? Tokens.spacing.extraLarge : 0))

    states: [
        State {
            name: "right"
            Config.screen: root.screen.name
            when: Config.bar.position === "right"

            AnchorChanges {
                target: osdWrapper
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: osd
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: notifications
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: sessionWrapper
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: session
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: utilities
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: toasts
                anchors.left: parent.left
                anchors.right: undefined
            }
            PropertyChanges {
                target: toasts
                anchors.leftMargin: Tokens.padding.medium + (sidebar.visible ? sidebar.width * (1 - sidebar.offsetScale) : 0)
                anchors.rightMargin: 0
            }
            AnchorChanges {
                target: recordBar
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: sidebar
                anchors.left: parent.left
                anchors.right: undefined
            }
            AnchorChanges {
                target: workspaceOverview
                anchors.left: undefined
                anchors.right: parent.right
            }
            AnchorChanges {
                target: assistant
                anchors.left: undefined
                anchors.right: parent.right
            }
        },

        State {
            name: "bottom"
            Config.screen: root.screen.name
            when: Config.bar.position === "bottom"

            AnchorChanges {
                target: notifications
                anchors.top: undefined
                anchors.bottom: parent.bottom
            }
            AnchorChanges {
                target: utilities
                anchors.bottom: undefined
                anchors.top: parent.top
            }
            AnchorChanges {
                target: recordBar
                anchors.bottom: undefined
                anchors.top: parent.top
            }
            AnchorChanges {
                target: toasts
                anchors.left: parent.left
                anchors.right: undefined
            }
            PropertyChanges {
                target: toasts
                anchors.leftMargin: Tokens.padding.medium + (sidebar.visible ? sidebar.width * (1 - sidebar.offsetScale) : 0)
                anchors.rightMargin: 0
            }
            AnchorChanges {
                target: sidebar
                anchors.top: utilities.bottom
                anchors.bottom: notifications.top
            }
            PropertyChanges {
                target: sidebar
                anchors.topMargin: -4
            }
        }
    ]

    Item {
        id: osdWrapper

        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.leftMargin: Config.bar.position === "right" ? sidebar.width * (1 - sidebar.offsetScale) + session.width * (1 - session.offsetScale) : 0
        anchors.rightMargin: Config.bar.position !== "right" ? sidebar.width * (1 - sidebar.offsetScale) + session.width * (1 - session.offsetScale) : 0
        clip: sidebar.visible || session.visible

        implicitWidth: osd.implicitWidth * (1 - osd.offsetScale)
        implicitHeight: osd.implicitHeight
        visible: osd.offsetScale < 1

        Osd.Wrapper {
            id: osd

            screen: root.screen
            screenState: root.screenState
            sidebarOrSessionVisible: sidebar.visible || session.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Notifications.Wrapper {
        id: notifications

        property bool shouldPush: popoutsWrapper.offsetScale < 1 && !popoutsWrapper.content.isDockPopout && !sidebar.visible && popoutsWrapper.content.currentSection === "end"

        screenState: root.screenState
        sidebarPanel: sidebar
        osdPanel: osdWrapper
        sessionPanel: sessionWrapper
        utilitiesPanel: utilities

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: (Config.bar.position === "top" && shouldPush) ? (popoutsWrapper.implicitHeight + Tokens.spacing.medium) : 0
        anchors.bottomMargin: (Config.bar.position === "bottom" && shouldPush) ? (popoutsWrapper.implicitHeight + Tokens.spacing.medium) : 0
    }

    Item {
        id: sessionWrapper

        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.leftMargin: Config.bar.position === "right" ? sidebar.width * (1 - sidebar.offsetScale) : 0
        anchors.rightMargin: Config.bar.position !== "right" ? sidebar.width * (1 - sidebar.offsetScale) : 0
        clip: sidebar.visible

        implicitWidth: session.implicitWidth * (1 - session.offsetScale)
        implicitHeight: session.implicitHeight
        visible: session.offsetScale < 1

        Session.Wrapper {
            id: session

            screenState: root.screenState
            sidebarVisible: sidebar.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Launcher.Wrapper {
        id: launcher

        screen: root.screen
        screenState: root.screenState
        panels: root

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -root.screenState.assistantShift / 2
        anchors.bottom: parent.bottom
    }

    EmojiKb.Wrapper {
        id: emojiKb

        screen: root.screen
        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -root.screenState.assistantShift / 2
        anchors.bottom: parent.bottom
    }

    Cheatsheet.Wrapper {
        id: cheatsheet

        screen: root.screen
        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    Dock.Wrapper {
        id: dock

        screen: root.screen
        screenState: root.screenState
        panels: root

        readonly property real hidden: -(vertical ? width : height) - 5 - gap
        property real homeW: 92
        property real homeH: 92
        readonly property rect home: {
            const w = homeW;
            const h = homeH;
            const hx = edge === "left" ? gap : edge === "right" ? root.width - w - gap : (root.width - w) / 2 - root.screenState.assistantShift / 2;
            const hy = edge === "top" ? gap : edge === "bottom" ? root.height - h - gap : (root.height - h) / 2;
            return Qt.rect(hx, hy, w, h);
        }

        onImplicitWidthChanged: if (implicitWidth > 8)
            homeW = implicitWidth
        onImplicitHeightChanged: if (implicitHeight > 8)
            homeH = implicitHeight

        blocked: [osdWrapper, notifications, sessionWrapper, launcher, emojiKb, cheatsheet, dashboard, popoutsWrapper, utilities, musicIsland, recordBar, toasts, sidebar, workspaceOverview, assistant].some(p => {
            if (!p || !p.visible || p.width < 8 || p.height < 8 || (p.offsetScale ?? 0) >= 0.95)
                return false;
            const m = Tokens.spacing.small;
            return p.x < home.x + home.width + m && p.x + p.width > home.x - m && p.y < home.y + home.height + m && p.y + p.height > home.y - m;
        })

        x: edge === "left" ? gap + hidden * offsetScale : edge === "right" ? root.width - width - gap - hidden * offsetScale : (root.width - width) / 2 - root.screenState.assistantShift / 2
        y: edge === "top" ? gap + hidden * offsetScale : edge === "bottom" ? root.height - height - gap - hidden * offsetScale : (root.height - height) / 2
    }

    Dashboard.Wrapper {
        id: dashboard

        readonly property string edge: ShellExtras.dashEdge
        readonly property real gap: ShellExtras.dashIsland ? ShellExtras.islandGap : 0
        readonly property real hidden: -(edge === "left" || edge === "right" ? width : height) - 5 - gap

        screenState: root.screenState

        x: edge === "left" ? gap + hidden * offsetScale : edge === "right" ? root.width - width - gap - hidden * offsetScale : (root.width - width) / 2 - root.screenState.assistantShift / 2
        y: edge === "top" ? gap + hidden * offsetScale : edge === "bottom" ? root.height - height - gap - hidden * offsetScale : (root.height - height) / 2
    }

    BarPopouts.ClipWrapper {
        id: popoutsWrapper

        screen: root.screen
        bar: root.bar
        borderThickness: root.borderThickness
        screenState: root.screenState
    }

    Utilities.Wrapper {
        id: utilities

        screenState: root.screenState
        sidebar: sidebar
        popouts: popoutsWrapper.content

        anchors.bottom: parent.bottom
        anchors.right: parent.right
    }

    MusicIsland.Wrapper {
        id: musicIsland

        screen: root.screen
        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -root.screenState.assistantShift / 2
        anchors.top: parent.top
    }

    RecordBar.Wrapper {
        id: recordBar

        screen: root.screen
        screenState: root.screenState

        anchors.bottom: parent.bottom
        anchors.right: parent.right
    }

    Toasts.Toasts {
        id: toasts

        anchors.bottom: sidebar.visible ? parent.bottom : (recordBar.visible && !utilities.visible ? recordBar.top : utilities.top)
        anchors.right: parent.right
        anchors.margins: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium + (sidebar.visible ? sidebar.width * (1 - sidebar.offsetScale) : 0)
    }

    Sidebar.Wrapper {
        id: sidebar

        property bool shouldPush: popoutsWrapper.offsetScale < 1 && !popoutsWrapper.content.isDockPopout && popoutsWrapper.content.currentSection === "end"

        screenState: root.screenState
        popouts: popoutsWrapper.content
        utilities: utilities

        anchors.top: notifications.bottom
        anchors.bottom: utilities.top
        anchors.right: parent.right
        anchors.topMargin: (Config.bar.position === "top" && shouldPush) ? (popoutsWrapper.implicitHeight + Tokens.spacing.medium) : -notifications.anchors.topMargin
        anchors.bottomMargin: (Config.bar.position === "bottom" && shouldPush) ? (popoutsWrapper.implicitHeight + Tokens.spacing.medium) : 0
    }

    WorkspaceOverview {
        id: workspaceOverview
        screen: root.screen

        anchors.left: parent.left
    }

    Assistente.Wrapper {
        id: assistant

        screenState: root.screenState

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: pushesBar ? root.screenState.assistantShift - implicitWidth - root.anchors.leftMargin : slideAmount
    }
}
