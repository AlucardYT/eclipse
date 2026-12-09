pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.filedialog
import "../../services"
import qs.i18n

Item {
    id: root

    required property ScreenState screenState
    required property FileDialog facePicker
    // Settings previews load only the pane on show and never start the terminal.
    property bool preview

    readonly property int page: Math.max(0, Math.min(screenState.dashboardPage, DashPanels.pages.length - 1))
    readonly property var dashboardTabs: DashPanels.pages[page].map(id => ({
                id,
                component: view.components[id],
                iconName: DashPanels.byId[id].icon,
                text: DashPanels.byId[id].label
            }))
    readonly property bool showTabs: dashboardTabs.length > 1
    readonly property bool showDots: DashPanels.pages.length > 1
    readonly property real dotsHeight: showDots ? dots.implicitHeight + Tokens.spacing.small : 0
    readonly property real headerHeight: (showTabs ? tabs.implicitHeight : 0) + (showDots ? dots.implicitHeight + Tokens.spacing.small : 0) + tabs.edgeMargin

    readonly property real nonAnimWidth: view.implicitWidth + viewWrapper.anchors.margins * 2
    readonly property real nonAnimHeight: headerHeight + view.implicitHeight + viewWrapper.anchors.margins * 2

    implicitWidth: nonAnimWidth
    implicitHeight: nonAnimHeight

    Tabs {
        id: tabs

        readonly property real edgeMargin: CUtils.clamp(Tokens.padding.large - Config.border.thickness, 0, Tokens.padding.large)

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        y: flipped ? parent.height - implicitHeight - edgeMargin - root.dotsHeight : edgeMargin + root.dotsHeight
        visible: root.showTabs

        flipped: ShellExtras.dashEdge === "bottom"

        nonAnimWidth: root.nonAnimWidth - anchors.margins * 2
        screenState: root.screenState
        tabs: root.dashboardTabs
    }

    ClippingRectangle {
        id: viewWrapper

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        y: {
            const near = root.showTabs ? tabs.implicitHeight + tabs.edgeMargin : tabs.edgeMargin;
            return Tokens.padding.large + (tabs.flipped ? 0 : near + root.dotsHeight);
        }
        height: parent.height - root.headerHeight - Tokens.padding.large * 2

        radius: Tokens.rounding.large
        color: "transparent"

        Flickable {
            id: view

            readonly property var components: ({
                    dash: dashComponent,
                    media: mediaComponent,
                    performance: performanceComponent,
                    elo: eloComponent,
                    weather: weatherComponent,
                    terminal: terminalComponent,
                    mixer: mixerComponent,
                    stopwatch: stopwatchComponent,
                    todo: todoComponent,
                    notes: notesComponent
                })
            readonly property int currentIndex: root.screenState.dashboardTab
            readonly property Item currentItem: {
                repeater.count;
                return repeater.itemAt(currentIndex);
            }

            property real lastValidImplicitWidth: 0
            property real lastValidImplicitHeight: 0
            property real lastValidContentX: 0

            anchors.fill: parent

            flickableDirection: Flickable.HorizontalFlick
            implicitWidth: currentItem?.implicitWidth > 0 ? currentItem.implicitWidth : lastValidImplicitWidth
            implicitHeight: currentItem?.implicitHeight > 0 ? currentItem.implicitHeight : lastValidImplicitHeight
            contentX: currentItem ? currentItem.x : lastValidContentX
            contentWidth: row.implicitWidth
            contentHeight: row.implicitHeight

            onImplicitWidthChanged: {
                if (currentItem?.implicitWidth > 0)
                    lastValidImplicitWidth = currentItem.implicitWidth;
            }
            onImplicitHeightChanged: {
                if (currentItem?.implicitHeight > 0)
                    lastValidImplicitHeight = currentItem.implicitHeight;
            }

            onContentXChanged: {
                if (currentItem && !moving) {
                    lastValidContentX = contentX;
                }

                if (!moving || !currentItem)
                    return;

                const x = contentX - currentItem.x;
                if (x > currentItem.implicitWidth / 2)
                    root.screenState.dashboardTab = Math.min(root.screenState.dashboardTab + 1, root.dashboardTabs.length - 1);
                else if (x < -currentItem.implicitWidth / 2)
                    root.screenState.dashboardTab = Math.max(root.screenState.dashboardTab - 1, 0);
            }

            onDragEnded: {
                if (!currentItem)
                    return;

                const x = contentX - currentItem.x;
                if (x > currentItem.implicitWidth / 10)
                    root.screenState.dashboardTab = Math.min(root.screenState.dashboardTab + 1, root.dashboardTabs.length - 1);
                else if (x < -currentItem.implicitWidth / 10)
                    root.screenState.dashboardTab = Math.max(root.screenState.dashboardTab - 1, 0);
                else
                    contentX = Qt.binding(() => currentItem?.x ?? 0);
            }

            RowLayout {
                id: row

                onImplicitWidthChanged: if (view.instant)
                    instantTimer.restart()

                Repeater {
                    id: repeater

                    model: ScriptModel {
                        values: root.dashboardTabs
                    }

                    delegate: Loader {
                        id: paneLoader

                        required property int index
                        required property var modelData

                        readonly property bool emVista: {
                            if (index === view.currentIndex)
                                return true;
                            const vx = Math.floor(view.visibleArea.xPosition * view.contentWidth);
                            const vex = Math.floor(vx + view.visibleArea.widthRatio * view.contentWidth);
                            return (vx >= x && vx <= x + implicitWidth) || (vex >= x && vex <= x + implicitWidth);
                        }

                        Layout.alignment: Qt.AlignTop
                        opacity: view.instant && index !== view.currentIndex ? 0 : 1

                        sourceComponent: modelData.component ?? null

                        active: !root.preview || (index === view.currentIndex && modelData.id !== "terminal")
                        asynchronous: !root.preview

                        Binding {
                            target: paneLoader.item
                            property: "visible"
                            value: paneLoader.emVista
                            when: paneLoader.item !== null
                        }
                    }
                }
            }

            Component {
                id: dashComponent

                Dash {
                    screenState: root.screenState
                    facePicker: root.facePicker
                }
            }

            Component {
                id: mediaComponent

                Media {
                    screenState: root.screenState
                }
            }

            Component {
                id: performanceComponent

                Performance {}
            }

            Component {
                id: eloComponent

                EloTab {}
            }

            Component {
                id: weatherComponent

                WeatherTab {}
            }

            Component {
                id: terminalComponent

                TerminalTab {}
            }

            Component {
                id: mixerComponent

                MixerTab {}
            }

            Component {
                id: stopwatchComponent

                StopwatchTab {}
            }

            Component {
                id: todoComponent

                TodoTab {}
            }

            Component {
                id: notesComponent

                NotesTab {}
            }

            property bool instant

            Timer {
                id: instantTimer

                interval: 180
                onTriggered: view.instant = false
            }

            Connections {
                target: root

                function onPageChanged(): void {
                    view.instant = true;
                    instantTimer.restart();
                }
            }

            Behavior on contentX {
                enabled: !view.instant

                Anim {}
            }
        }
    }

    PageDots {
        id: dots

        anchors.horizontalCenter: parent.horizontalCenter
        y: tabs.flipped ? parent.height - implicitHeight - tabs.edgeMargin : tabs.edgeMargin
        visible: root.showDots
        count: DashPanels.pages.length
        current: root.page
        onPicked: index => root.screenState.dashboardPage = index
    }

    Behavior on implicitWidth {
        Anim {}
    }

    Behavior on implicitHeight {
        Anim {}
    }
}
