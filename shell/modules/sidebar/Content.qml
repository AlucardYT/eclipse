import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import "../dashboard/dash" as DashTab

Item {
    id: root

    required property Props props
    required property ScreenState screenState

    property var popouts
    property var utilities

    readonly property bool isBarHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"
    readonly property bool showPopoutSeparator: isBarHorizontal && root.screenState.sidebar && popouts && popouts.hasCurrent && popouts.currentName !== "dockhover" && popouts.currentName !== "dockcontext" && popouts.currentName !== "activewindow" && popouts.currentName !== "github"

    property string activeTab: "notifications"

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

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.row: isBarHorizontal ? 1 : 0
            spacing: Tokens.spacing.medium

            Header {
                Layout.fillWidth: true
                screenState: root.screenState
                active: root.screenState.sidebar
            }

            QuickPanel {
                Layout.fillWidth: true
                visible: ShellExtras.sidebarQuick
                screenState: root.screenState
                popouts: root.popouts
            }

            // ---------- notificações ----------
            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 200

                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainerLow

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // cabeçalho: título (ou abas, com Notícias ligada) + silenciar + limpar
                    RowLayout {
                        id: headerContainer

                        Layout.fillWidth: true
                        Layout.margins: Tokens.padding.small
                        Layout.leftMargin: Tokens.padding.large
                        Layout.bottomMargin: 0
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            visible: tabRepeater.count <= 1
                            text: Notifs.dnd ? "notifications_paused" : "notifications"
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.small
                        }

                        StyledText {
                            visible: tabRepeater.count <= 1
                            text: Notifs.dnd ? Tr.tr("Silenciado") : Tr.tr("Notificações")
                            font: Tokens.font.label.large
                        }

                        StyledRect {
                            visible: tabRepeater.count <= 1 && notifDock.notifCount > 0
                            implicitWidth: Math.max(implicitHeight, countText.implicitWidth + Tokens.padding.small * 2)
                            implicitHeight: countText.implicitHeight + 4
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3primary

                            StyledText {
                                id: countText

                                anchors.centerIn: parent
                                text: notifDock.notifCount
                                color: Colours.palette.m3onPrimary
                                font: Tokens.font.label.small
                            }
                        }

                        Item {
                            visible: tabRepeater.count <= 1
                            Layout.fillWidth: true
                        }

                        Repeater {
                            id: tabRepeater

                            model: {
                                var tabs = [
                                    { id: "notifications", label: Tr.tr("Notificações"), icon: "notifications" }
                                ];
                                if (GlobalConfig.sidebar.showNews !== false)
                                    tabs.push({ id: "news", label: Tr.tr("Notícias"), icon: "newspaper" });
                                return tabs;
                            }

                            delegate: StyledRect {
                                id: tabBtn

                                required property var modelData
                                readonly property bool active: root.activeTab === modelData.id

                                visible: tabRepeater.count > 1
                                Layout.fillWidth: true
                                implicitHeight: tabRow.implicitHeight + Tokens.padding.small * 2
                                radius: Tokens.rounding.full
                                color: active ? Colours.palette.m3secondaryContainer : "transparent"

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    color: Colours.palette.m3onSurface
                                    onClicked: root.activeTab = tabBtn.modelData.id
                                }

                                Row {
                                    id: tabRow

                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.small

                                    MaterialIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: tabBtn.modelData.icon
                                        color: tabBtn.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                        fontStyle: Tokens.font.icon.small
                                        fill: tabBtn.active ? 1 : 0
                                    }

                                    StyledText {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: tabBtn.modelData.label
                                        color: tabBtn.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                        font: Tokens.font.label.large
                                    }
                                }
                            }
                        }

                        IconButton {
                            type: IconButton.Text
                            icon: Notifs.dnd ? "notifications_off" : "notifications_active"
                            font: Tokens.font.icon.small
                            isToggle: true
                            checked: Notifs.dnd
                            onClicked: Notifs.dnd = !Notifs.dnd
                        }

                        IconButton {
                            type: IconButton.Text
                            icon: "clear_all"
                            font: Tokens.font.icon.small
                            visible: root.activeTab === "notifications"
                            disabled: notifDock.notifCount === 0
                            onClicked: notifDock.clearAll()
                        }
                    }

                    // Content Panel Stack
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        NotifDock {
                            id: notifDock

                            objectName: "sidebarNotifications"
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: parent.width
                            x: root.activeTab === "notifications" ? 0 : -width
                            opacity: root.activeTab === "notifications" ? 1 : 0
                            visible: opacity > 0
                            props: root.props
                            screenState: root.screenState
                            showHeader: false
                            compactEmpty: true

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

            // ---------- calendário recolhível ----------
            StyledRect {
                id: calCard

                property bool expanded: false

                Layout.fillWidth: true
                visible: ShellExtras.sidebarCalendar
                implicitHeight: calHeader.implicitHeight + Tokens.padding.small * 2 + (expanded ? calLoader.implicitHeight : 0)
                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainerLow
                clip: true

                Behavior on implicitHeight {
                    Anim {}
                }

                RowLayout {
                    id: calHeader

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: Tokens.padding.small
                    anchors.leftMargin: Tokens.padding.large
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: "calendar_month"
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.small
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Time.format("dddd, d MMMM")
                        font: Tokens.font.label.large
                        elide: Text.ElideRight
                    }

                    IconButton {
                        type: IconButton.Text
                        icon: calCard.expanded ? "expand_more" : "expand_less"
                        onClicked: calCard.expanded = !calCard.expanded
                    }
                }

                Loader {
                    id: calLoader

                    anchors.top: calHeader.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: Tokens.padding.small
                    active: calCard.expanded

                    sourceComponent: Item {
                        implicitHeight: cal.implicitHeight

                        DashTab.Calendar {
                            id: cal

                            screenState: root.screenState
                        }
                    }
                }
            }
        }

        // Utilities Separator
        StyledRect {
            visible: utilities && utilities.offsetScale < 1
            Layout.row: Config.bar.position === "bottom" ? 0 : (Config.bar.position === "top" ? 2 : 1)
            Layout.topMargin: Config.bar.position === "bottom" ? 0 : (visible ? 18 : 0)
            Layout.bottomMargin: Config.bar.position === "bottom" ? (visible ? 18 : 0) : 0
            Layout.fillWidth: true
            implicitHeight: 1

            color: Colours.tPalette.m3outlineVariant
        }

        // Popout Separator
        StyledRect {
            visible: showPopoutSeparator
            Layout.row: Config.bar.position === "bottom" ? 2 : 0
            Layout.topMargin: Config.bar.position === "top" ? 0 : 12
            Layout.bottomMargin: Config.bar.position === "top" ? 12 : 0
            Layout.fillWidth: true
            implicitHeight: 1

            color: Colours.tPalette.m3outlineVariant
        }
    }
}
