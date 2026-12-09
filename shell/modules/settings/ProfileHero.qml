pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.components.images
import qs.services
import qs.utils
import qs.i18n

// The top of the start page: the same banner and profile picture as the sidebar
// header (bottom-left corner), bigger, with a greeting. The banner and the photo
// are shared, so changing them here changes them there too.
StyledClippingRect {
    id: root

    property string eyebrow
    property string heading
    property string blurb
    property var stats: []

    readonly property real bannerHeight: Math.round(Math.min(260, Math.max(170, width * 0.22)))
    readonly property real avatarSize: width > 760 ? 132 : 96

    Layout.fillWidth: true
    implicitHeight: bannerHeight + Math.max(info.implicitHeight, avatarSize * 0.45) + Tokens.padding.large * 2
    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surfaceContainer

    Item {
        id: banner

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.bannerHeight

        ProfileBanner {
            anchors.fill: parent
            sourceScale: 1
            active: SettingsUi.open
        }

        // Fades the banner into the card under the photo.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: parent.height * 0.45
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 1
                    color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.55)
                }
            }
        }

        Row {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.small

            IconButton {
                id: bannerBtn

                type: IconButton.Tonal
                icon: "wallpaper"
                onClicked: bannerMenu.expanded = !bannerMenu.expanded
            }

            IconButton {
                type: IconButton.Tonal
                icon: "edit"
                onClicked: SettingsUi.customising = SettingsUi.customising === "home" ? "" : "home"
            }
        }
    }

    Menu {
        id: bannerMenu

        attachTo: bannerBtn
        marginY: Tokens.spacing.small
        active: ShellExtras.sidebarBanner === "custom" ? customItem : wallpaperItem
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
                onClicked: bannerPicker.open()
            }
        ]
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

    FileDialog {
        id: facePicker

        title: Tr.tr("Select a profile picture")
        filterLabel: Tr.tr("Image files")
        filters: Images.validImageExtensions
        onAccepted: path => {
            if (CUtils.copyFile(Qt.resolvedUrl(path), Qt.resolvedUrl(`${Paths.home}/.face`)))
                avatar.reload();
            else
                Quickshell.execDetached(["notify-send", "-a", "eclipse-shell", "-u", "critical", Tr.tr("Unable to change profile picture"), Tr.tr("Failed to change profile picture to %1").arg(Paths.shortenHome(path))]);
        }
    }

    ProfileAvatar {
        id: avatar

        z: 2
        x: Tokens.padding.extraLarge
        y: root.bannerHeight - root.avatarSize * 0.55
        size: root.avatarSize
        ring: 6
        ringColour: Colours.palette.m3surfaceContainer
        playing: SettingsUi.open

        // Hover: a camera to swap the photo.
        StyledRect {
            anchors.centerIn: parent
            width: 44
            height: 44
            radius: 22
            color: Qt.alpha(Colours.palette.m3scrim, 0.55)
            opacity: faceArea.containsMouse ? 1 : 0

            Behavior on opacity {
                Anim {
                    type: Anim.FastEffects
                }
            }

            MaterialIcon {
                anchors.centerIn: parent
                text: "photo_camera"
                color: "white"
            }
        }

        MouseArea {
            id: faceArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: facePicker.open()
        }
    }

    ColumnLayout {
        id: info

        anchors.top: banner.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.padding.medium
        anchors.leftMargin: avatar.x + root.avatarSize + Tokens.spacing.extraLarge
        anchors.rightMargin: Tokens.padding.extraLarge
        spacing: 2

        StyledText {
            Layout.fillWidth: true
            text: root.eyebrow
            font: Tokens.font.label.large
            color: SettingsUi.accent
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            text: root.heading
            font.family: Tokens.font.headline.medium.family
            font.pointSize: Tokens.font.headline.medium.pointSize * 1.35
            font.weight: Font.Medium
            color: Colours.palette.m3onSurface
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            visible: text !== ""
            text: root.blurb
            font: Tokens.font.body.large
            color: Colours.palette.m3onSurfaceVariant
            wrapMode: Text.WordWrap
        }

        Flow {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            visible: root.stats.length > 0
            spacing: Tokens.spacing.small

            Repeater {
                model: root.stats

                StyledRect {
                    id: pill

                    required property var modelData

                    implicitWidth: pillRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: 30
                    radius: Tokens.rounding.full
                    color: Colours.tPalette.m3surfaceContainerHigh

                    Row {
                        id: pillRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: pill.modelData.icon
                            fontStyle: Tokens.font.icon.small
                            color: SettingsUi.accent
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: pill.modelData.text
                            font: Tokens.font.label.medium
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }
                }
            }
        }
    }
}
