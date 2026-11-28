pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.i18n

Item {
    id: root

    required property Props props
    required property ScreenState screenState

    property var popouts
    property var utilities

    readonly property bool isBarHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"
    readonly property bool showPopoutSeparator: isBarHorizontal && root.screenState.sidebar && popouts && popouts.hasCurrent && popouts.currentName !== "dockhover" && popouts.currentName !== "dockcontext" && popouts.currentName !== "activewindow" && popouts.currentName !== "github"

    property string activeTab: "notifications"

    readonly property int notifCount: Notifs.list.reduce((acc, n) => n.closed ? acc : acc + 1, 0)
    readonly property var tabs: {
        const list = [
            {
                id: "notifications",
                label: notifCount > 0 ? `${notifCount} ${Tr.trCtxN("notificação", "notificações", notifCount, "notification count label, number shown separately")}` : Tr.tr("Notificações"),
                icon: "notifications"
            }
        ];
        if (GlobalConfig.sidebar.showNews !== false)
            list.push({
                id: "news",
                label: Tr.tr("Notícias"),
                icon: "newspaper"
            });
        return list;
    }
    readonly property int activeIndex: Math.max(0, tabs.findIndex(t => t.id === activeTab))

    Connections {
        target: GlobalConfig.sidebar
        function onShowNewsChanged() { checkTabs(); }
    }

    Connections {
        target: root.screenState
        function onSidebarChanged() {
            if (root.screenState.sidebar) {
                root.activeTab = Visibilities.initialSidebarTab;
                checkTabs();
            }
        }
    }

    function checkTabs() {
        if (root.activeTab !== "notifications" && root.activeTab !== "news")
            root.activeTab = "notifications";
        if (GlobalConfig.sidebar.showNews === false) {
            if (root.activeTab === "news") {
                root.activeTab = "notifications";
            }
        }
    }

    Component.onCompleted: checkTabs()

    GridLayout {
        id: layout

        anchors.fill: parent
        columns: 1
        rowSpacing: Tokens.spacing.medium

        Surface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.row: isBarHorizontal ? 1 : 0

            level: Surface.Low
            radius: Tokens.rounding.large

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Item {
                    id: headerContainer

                    Layout.fillWidth: true
                    implicitHeight: tabBar.implicitHeight + tabBar.anchors.topMargin + indicator.implicitHeight + indicator.anchors.topMargin + separator.implicitHeight
                    visible: tabBar.count > 1

                    T.TabBar {
                        id: tabBar

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.rightMargin: Tokens.padding.medium
                        anchors.topMargin: Tokens.padding.medium

                        currentIndex: root.activeIndex
                        onCurrentIndexChanged: if (root.tabs[currentIndex])
                            root.activeTab = root.tabs[currentIndex].id
                        implicitHeight: contentHeight
                        background: null
                        contentItem: RowLayout {
                            spacing: 0

                            Repeater {
                                model: tabBar.contentModel
                            }
                        }

                        Repeater {
                            model: ScriptModel {
                                values: root.tabs
                            }

                            delegate: SidebarTab {
                                required property var modelData

                                tabId: modelData.id
                                iconName: modelData.icon
                                text: modelData.label
                            }
                        }
                    }

                    AccentGlow {
                        target: indicator
                        strength: 0.9
                    }

                    Item {
                        id: indicator

                        readonly property real tabWidth: tabBar.width / Math.max(1, tabBar.count)

                        anchors.top: tabBar.bottom
                        anchors.topMargin: Tokens.sizes.dashboard.tabIndicatorSpacing

                        implicitWidth: tabBar.currentItem?.implicitWidth ?? tabWidth
                        implicitHeight: Tokens.sizes.dashboard.tabIndicatorHeight
                        x: tabBar.x + tabWidth * tabBar.currentIndex + (tabWidth - implicitWidth) / 2

                        clip: true

                        StyledRect {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            implicitHeight: parent.implicitHeight * 2

                            color: Colours.palette.m3primary
                            radius: Tokens.rounding.full
                        }

                        Behavior on x {
                            Anim {}
                        }

                        Behavior on implicitWidth {
                            Anim {}
                        }
                    }

                    StyledRect {
                        id: separator

                        anchors.top: indicator.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right

                        implicitHeight: 1
                        color: Colours.palette.m3outlineVariant
                    }
                }

                // Content Panel Stack
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    NotifDock {
                        objectName: "sidebarNotifications"
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width
                        x: root.activeTab === "notifications" ? 0 : -width
                        opacity: root.activeTab === "notifications" ? 1 : 0
                        visible: opacity > 0
                        props: root.props
                        screenState: root.screenState
                        showTitle: !headerContainer.visible

                        Behavior on x { Anim { type: Anim.DefaultSpatial } }
                        Behavior on opacity { Anim { type: Anim.DefaultSpatial } }
                    }

                    News {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width
                        x: root.activeTab === "news" ? 0 : width
                        opacity: root.activeTab === "news" ? 1 : 0
                        visible: opacity > 0
                        
                        Behavior on x { Anim { type: Anim.DefaultSpatial } }
                        Behavior on opacity { Anim { type: Anim.DefaultSpatial } }
                    }
                }
            }
        }

        // Utilities Separator
        StyledRect {
            visible: utilities && utilities.offsetScale < 1
            Layout.row: Config.bar.position === "bottom" ? 0 : (Config.bar.position === "top" ? 2 : 1)
            Layout.topMargin: Config.bar.position === "bottom" ? 0 : (visible ? Tokens.spacing.large : 0)
            Layout.bottomMargin: Config.bar.position === "bottom" ? (visible ? Tokens.spacing.large : 0) : 0
            Layout.fillWidth: true
            implicitHeight: 1

            color: Colours.tPalette.m3outlineVariant
        }

        // Popout Separator
        StyledRect {
            visible: showPopoutSeparator
            Layout.row: Config.bar.position === "bottom" ? 2 : 0
            Layout.topMargin: Config.bar.position === "top" ? 0 : Tokens.spacing.medium
            Layout.bottomMargin: Config.bar.position === "top" ? Tokens.spacing.medium : 0
            Layout.fillWidth: true
            implicitHeight: 1

            color: Colours.tPalette.m3outlineVariant
        }
    }

    component SidebarTab: T.TabButton {
        id: tab

        required property string tabId
        required property string iconName
        readonly property bool current: T.TabBar.tabBar.currentItem === this

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitWidth: implicitContentWidth
        implicitHeight: implicitContentHeight
        background: null

        contentItem: CustomMouseArea {
            id: mouse

            function onWheel(event: WheelEvent): void {
                const i = root.activeIndex + (event.angleDelta.y < 0 ? 1 : event.angleDelta.y > 0 ? -1 : 0);
                const next = root.tabs[Math.max(0, Math.min(i, root.tabs.length - 1))];
                if (next)
                    root.activeTab = next.id;
            }

            implicitWidth: Math.max(icon.width, label.width)
            implicitHeight: icon.height + label.height

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onPressed: root.activeTab = tab.tabId

            StateLayer {
                anchors.fill: undefined
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: parent.height + Tokens.sizes.dashboard.tabIndicatorSpacing * 2

                radius: Tokens.rounding.medium
                color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurface
                onClicked: root.activeTab = tab.tabId
            }

            MaterialIcon {
                id: icon

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: label.top

                text: tab.iconName
                color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                fill: tab.current ? 1 : 0
                fontStyle: Tokens.font.icon.medium

                Behavior on fill {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            StyledText {
                id: label

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom

                text: tab.text
                color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            }
        }
    }
}
