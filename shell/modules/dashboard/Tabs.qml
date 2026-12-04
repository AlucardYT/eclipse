pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services

Item {
    id: root

    required property real nonAnimWidth
    required property ScreenState screenState
    required property var tabs
    property bool flipped

    readonly property alias count: bar.count

    implicitHeight: bar.implicitHeight + Tokens.sizes.dashboard.tabIndicatorSpacing * 2 + indicator.implicitHeight + separator.implicitHeight

    TabBar {
        id: bar

        anchors.left: parent.left
        anchors.right: parent.right
        y: root.flipped ? separator.implicitHeight + indicator.implicitHeight + Tokens.sizes.dashboard.tabIndicatorSpacing : Tokens.sizes.dashboard.tabIndicatorSpacing

        function sync(): void {
            const wanted = Math.max(0, Math.min(root.screenState.dashboardTab, count - 1));
            if (count > 0 && currentIndex !== wanted)
                setCurrentIndex(wanted);
        }

        function refresh(): void {
            if (count === 0)
                return;
            const wanted = Math.max(0, Math.min(root.screenState.dashboardTab, count - 1));
            currentIndex = -1;
            setCurrentIndex(wanted);
        }

        implicitHeight: contentHeight
        background: null
        contentItem: RowLayout {
            spacing: 0

            Repeater {
                model: bar.contentModel
            }
        }

        onCurrentIndexChanged: {
            if (currentIndex >= 0 && root.screenState.dashboardTab !== currentIndex)
                root.screenState.dashboardTab = currentIndex;
        }
        onCountChanged: Qt.callLater(refresh)
        Component.onCompleted: sync()

        Repeater {
            model: ScriptModel {
                values: root.tabs
            }

            delegate: Tab {
                required property var modelData

                iconName: modelData.iconName
                text: modelData.text
            }
        }
    }

    onTabsChanged: Qt.callLater(bar.refresh)

    Connections {
        target: root.screenState

        function onDashboardTabChanged(): void {
            bar.sync();
        }
    }

    AccentGlow {
        target: indicator
        strength: 0.9
    }

    Item {
        id: indicator

        y: root.flipped ? separator.implicitHeight : Tokens.sizes.dashboard.tabIndicatorSpacing * 2 + bar.implicitHeight

        implicitWidth: {
            const tab = bar.currentItem;
            if (tab)
                return tab.implicitWidth;
            const width = (root.nonAnimWidth - bar.spacing * (bar.count - 1)) / bar.count;
            return width;
        }
        implicitHeight: Tokens.sizes.dashboard.tabIndicatorHeight

        x: {
            const tab = bar.currentItem;
            const width = (root.nonAnimWidth - bar.spacing * (bar.count - 1)) / bar.count;
            const tabWidth = tab?.implicitWidth ?? width;
            return width * bar.currentIndex + (width - tabWidth) / 2;
        }

        clip: true

        StyledRect {
            anchors.top: root.flipped ? undefined : parent.top
            anchors.bottom: root.flipped ? parent.bottom : undefined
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

        y: root.flipped ? 0 : Tokens.sizes.dashboard.tabIndicatorSpacing * 2 + bar.implicitHeight + indicator.implicitHeight
        anchors.left: parent.left
        anchors.right: parent.right

        implicitHeight: 1
        color: Colours.palette.m3outlineVariant
    }

    component Tab: TabButton {
        id: tab

        required property string iconName
        readonly property bool current: TabBar.tabBar.currentItem === this

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitWidth: implicitContentWidth
        implicitHeight: implicitContentHeight
        background: null

        contentItem: CustomMouseArea {
            id: mouse

            implicitWidth: Math.max(icon.width, label.width)
            implicitHeight: icon.height + label.height

            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onPressed: root.screenState.dashboardTab = tab.TabBar.index

            function onWheel(event: WheelEvent): void {
                if (event.angleDelta.y < 0)
                    root.screenState.dashboardTab = Math.min(root.screenState.dashboardTab + 1, bar.count - 1);
                else if (event.angleDelta.y > 0)
                    root.screenState.dashboardTab = Math.max(root.screenState.dashboardTab - 1, 0);
            }

            StateLayer {
                id: stateLayer

                anchors.fill: undefined
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: parent.height + Tokens.sizes.dashboard.tabIndicatorSpacing * 2

                radius: Tokens.rounding.medium
                color: tab.current ? Colours.palette.m3primary : Colours.palette.m3onSurface
                onClicked: root.screenState.dashboardTab = tab.TabBar.index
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
