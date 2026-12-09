pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.components.images
import qs.services
import qs.utils
import qs.i18n
import qs.modules.settings

SurfaceClip {
    id: root

    required property ScreenState screenState
    property bool active: true

    readonly property int bannerHeight: 132
    readonly property int avatarSize: 72

    readonly property bool custom: bannerMedia.custom

    implicitHeight: bannerHeight + infoRow.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.large

    Item {
        id: banner

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.bannerHeight

        ProfileBanner {
            id: bannerMedia

            anchors.fill: parent
            active: root.active
        }

        IconButton {
            id: bannerBtn

            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Tokens.padding.small
            type: IconButton.Tonal
            icon: "wallpaper"
            font: Tokens.font.icon.small
            opacity: bannerMouse.containsMouse || bannerBtn.stateLayer.containsMouse || bannerMenu.expanded ? 1 : 0
            onClicked: bannerMenu.expanded = !bannerMenu.expanded

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }

        MouseArea {
            id: bannerMouse

            anchors.fill: parent
            z: -1
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }
    }

    Menu {
        id: bannerMenu

        attachTo: bannerBtn
        marginY: Tokens.spacing.small
        active: root.custom ? customItem : wallpaperItem
        items: [
            MenuItem {
                id: wallpaperItem

                icon: "wallpaper"
                text: Tr.tr("Use wallpaper")
                onClicked: ShellExtras.sidebarBanner = "wallpaper"
            },
            MenuItem {
                id: customItem

                icon: "add_photo_alternate"
                text: Tr.tr("Choose image, GIF or video…")
                onClicked: {
                    root.screenState.sidebar = false;
                    root.screenState.utilities = false;
                    bannerPicker.open();
                }
            }
        ]

        onExpandedChanged: if (expanded)
            active = root.custom ? customItem : wallpaperItem
    }

    Connections {
        target: root

        function onActiveChanged(): void {
            if (!root.active)
                bannerMenu.expanded = false;
        }
    }

    FileDialog {
        id: bannerPicker

        title: Tr.tr("Choose sidebar banner")
        filterLabel: Tr.tr("Images, GIFs and videos")
        filters: [...Images.validImageExtensions, ...Images.validVideoExtensions]
        onAccepted: path => {
            ShellExtras.sidebarBannerPath = path;
            ShellExtras.sidebarBanner = "custom";
        }
    }

    ProfileAvatar {
        id: avatar

        x: Tokens.padding.large
        y: root.bannerHeight - root.avatarSize * 0.55
        z: 2
        size: root.avatarSize
        playing: root.active
    }

    RowLayout {
        id: infoRow

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: banner.bottom
        anchors.leftMargin: avatar.x + root.avatarSize + Tokens.spacing.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.topMargin: Tokens.padding.medium
        spacing: Tokens.spacing.small

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                Layout.fillWidth: true
                text: SysInfo.user || Quickshell.env("USER")
                font: Tokens.font.title.medium
                elide: Text.ElideRight
            }

            StyledText {
                Layout.fillWidth: true
                text: Tr.trCtx("up %1", "system uptime").arg(SysInfo.uptimeCompact || SysInfo.uptimeShort)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }

        IconButton {
            type: IconButton.Text
            icon: "restart_alt"
            font: Tokens.font.icon.small
            onClicked: Quickshell.execDetached(["systemctl", "--user", "restart", "eclipse-shell"])
        }

        IconButton {
            type: IconButton.Text
            icon: "settings"
            font: Tokens.font.icon.small
            onClicked: {
                root.screenState.sidebar = false;
                root.screenState.utilities = false;
                SettingsUi.show("home");
            }
        }

        IconButton {
            icon: "power_settings_new"
            font: Tokens.font.icon.small
            inactiveColour: Colours.palette.m3errorContainer
            inactiveOnColour: Colours.palette.m3onErrorContainer
            onClicked: {
                root.screenState.sidebar = false;
                root.screenState.utilities = false;
                root.screenState.session = true;
            }
        }
    }
}
