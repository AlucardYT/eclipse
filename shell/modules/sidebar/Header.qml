pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtMultimedia
import Quickshell
import Quickshell.Io
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.effects
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n
import qs.modules.nexus as Nexus

// Cabeçalho da barra lateral (estilo ii): banner (wallpaper ou imagem/gif/vídeo
// escolhido), foto ~/.face em forma de cookie, tempo ligado e botões.
SurfaceClip {
    id: root

    required property ScreenState screenState
    property bool active: true // só anima (vídeo/gif) com o painel aberto

    readonly property int bannerHeight: 132
    readonly property int avatarSize: 72

    // ---------- banner ----------
    readonly property bool custom: ShellExtras.sidebarBanner === "custom" && ShellExtras.sidebarBannerPath !== ""
    readonly property string customPath: ShellExtras.sidebarBannerPath
    readonly property bool customMoves: custom && (Images.isValidVideoByName(customPath.toLowerCase()) || customPath.toLowerCase().endsWith(".gif"))
    readonly property string cacheDir: `${Paths.cache}/banner`
    readonly property string cacheFile: customMoves ? `${cacheDir}/${Qt.md5(customPath)}.mp4` : ""
    property bool cacheReady: false

    readonly property string imageSource: {
        if (custom && !customMoves)
            return customPath;
        if (custom && customMoves && !cacheReady)
            return ""; // convertendo
        if (!custom)
            return Wallpapers.getThumbnailPath(Wallpapers.actualCurrent);
        return "";
    }

    function prepareCache(): void {
        cacheReady = false;
        if (!customMoves)
            return;
        checkProc.exec(["test", "-s", cacheFile]);
    }

    onCacheFileChanged: prepareCache()
    Component.onCompleted: prepareCache()

    implicitHeight: bannerHeight + infoRow.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.large

    Process {
        id: checkProc

        onExited: code => { // qmllint disable signal-handler-parameters
            if (code === 0)
                root.cacheReady = true;
            else
                convertProc.exec(["sh", "-c", 'mkdir -p "$1" && ffmpeg -y -loglevel error -i "$2" -t 30 -vf "scale=480:-2,fps=15" -an -c:v libx264 -preset veryfast -crf 30 -pix_fmt yuv420p -movflags +faststart "$3.tmp.mp4" && mv "$3.tmp.mp4" "$3"', "banner", root.cacheDir, root.customPath, root.cacheFile]);
        }
    }

    Process {
        id: convertProc

        onExited: code => { // qmllint disable signal-handler-parameters
            root.cacheReady = code === 0;
            if (code !== 0)
                console.warn("[sidebar] banner: ffmpeg falhou para", root.customPath);
        }
    }

    Item {
        id: banner

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.bannerHeight

        StyledRect {
            anchors.fill: parent
            color: Colours.palette.m3surfaceContainerHigh
        }

        Image {
            anchors.fill: parent
            visible: !root.customMoves
            source: root.imageSource ? Qt.resolvedUrl(root.imageSource) : ""
            asynchronous: true
            cache: false
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: width * 1.5
        }

        Loader {
            anchors.fill: parent
            active: root.customMoves && root.cacheReady

            sourceComponent: Item {
                MediaPlayer {
                    id: player

                    source: Qt.resolvedUrl(root.cacheFile)
                    loops: MediaPlayer.Infinite
                    videoOutput: out
                    autoPlay: false
                    Component.onCompleted: if (root.active)
                        play()
                }

                Connections {
                    target: root

                    function onActiveChanged(): void {
                        if (root.active)
                            player.play();
                        else
                            player.pause();
                    }
                }

                VideoOutput {
                    id: out

                    anchors.fill: parent
                    fillMode: VideoOutput.PreserveAspectCrop
                }
            }
        }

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
                    color: Qt.alpha(Colours.tPalette.m3surfaceContainer, 0.85)
                }
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            visible: root.custom && root.customMoves && !root.cacheReady
            text: "hourglass_top"
            color: Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.large
        }

        // trocar o banner
        StyledRect {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Tokens.padding.small
            implicitWidth: 32
            implicitHeight: 32
            radius: Tokens.rounding.full
            color: Qt.alpha(Colours.palette.m3surface, bannerMouse.containsMouse || editMouse.containsMouse ? 0.75 : 0)

            MaterialIcon {
                anchors.centerIn: parent
                text: "wallpaper"
                color: Colours.palette.m3onSurface
                opacity: bannerMouse.containsMouse || editMouse.containsMouse ? 1 : 0
                fontStyle: Tokens.font.icon.small

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            MouseArea {
                id: editMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: bannerMenu.visible = !bannerMenu.visible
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

    // menu simples: wallpaper / escolher arquivo
    StyledRect {
        id: bannerMenu

        visible: false
        z: 3
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 44
        anchors.rightMargin: Tokens.padding.small
        implicitWidth: menuCol.implicitWidth + Tokens.padding.small * 2
        implicitHeight: menuCol.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.medium
        color: Colours.palette.m3surfaceContainerHighest

        Column {
            id: menuCol

            anchors.centerIn: parent

            Repeater {
                model: [
                    {
                        id: "wallpaper",
                        icon: "wallpaper",
                        text: Tr.tr("Usar o wallpaper")
                    },
                    {
                        id: "custom",
                        icon: "add_photo_alternate",
                        text: Tr.tr("Escolher imagem, GIF ou vídeo…")
                    }
                ]

                delegate: Item {
                    id: menuItem

                    required property var modelData

                    implicitWidth: itemRow.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: itemRow.implicitHeight + Tokens.padding.small * 2

                    StateLayer {
                        radius: Tokens.rounding.small
                        color: Colours.palette.m3onSurface
                        onClicked: {
                            bannerMenu.visible = false;
                            if (menuItem.modelData.id === "wallpaper") {
                                ShellExtras.sidebarBanner = "wallpaper";
                            } else {
                                root.screenState.sidebar = false;
                root.screenState.utilities = false;
                                bannerPicker.open();
                            }
                        }
                    }

                    Row {
                        id: itemRow

                        anchors.verticalCenter: parent.verticalCenter
                        x: Tokens.padding.medium
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: menuItem.modelData.icon
                            color: Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.small
                            fill: (menuItem.modelData.id === "custom") === root.custom ? 1 : 0
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: menuItem.modelData.text
                            font: Tokens.font.label.large
                        }
                    }
                }
            }
        }
    }

    FileDialog {
        id: bannerPicker

        title: Tr.tr("Escolha o banner da barra lateral")
        filterLabel: Tr.tr("Imagens, GIFs e vídeos")
        filters: [...Images.validImageExtensions, ...Images.validVideoExtensions]
        onAccepted: path => {
            ShellExtras.sidebarBannerPath = path;
            ShellExtras.sidebarBanner = "custom";
        }
    }

    // ---------- foto ----------
    Item {
        id: avatar

        x: Tokens.padding.large
        y: root.bannerHeight - root.avatarSize * 0.55
        z: 2
        width: root.avatarSize
        height: root.avatarSize

        MaterialShape {
            anchors.centerIn: parent
            implicitSize: root.avatarSize + 8
            shape: GlobalConfig.dashboard.profilePicShape
            color: Colours.palette.m3surfaceContainer
        }

        MaterialShape {
            id: avatarShape

            anchors.centerIn: parent
            implicitSize: root.avatarSize
            shape: GlobalConfig.dashboard.profilePicShape
            color: Colours.palette.m3primaryContainer
            layer.enabled: true
        }

        Item {
            anchors.fill: parent
            layer.enabled: true
            layer.effect: Mask {
                maskSource: avatarShape
            }

            MaterialIcon {
                anchors.centerIn: parent
                visible: face.status !== Image.Ready
                text: "person"
                color: Colours.palette.m3onPrimaryContainer
                fontStyle: Tokens.font.icon.large
            }

            AnimatedImage {
                id: face

                anchors.fill: parent
                source: `file://${Paths.home}/.face`
                asynchronous: true
                cache: false
                fillMode: Image.PreserveAspectCrop
                playing: root.active
            }
        }
    }

    // ---------- tempo ligado + botões ----------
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
                // TRANSLATORS: %1 = system uptime, e.g. "1 hour, 17 minutes"
                text: Tr.trCtx("ligado há %1", "system uptime").arg(SysInfo.uptimeCompact || SysInfo.uptimeShort)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }

        IconButton {
            type: IconButton.Text
            icon: "restart_alt"
            font: Tokens.font.icon.small
            onClicked: Quickshell.execDetached(["systemctl", "--user", "restart", "eclipse-shell"]) // reinicia o shell (antes recarregava o Hyprland)
        }

        IconButton {
            type: IconButton.Text
            icon: "settings"
            font: Tokens.font.icon.small
            onClicked: {
                root.screenState.sidebar = false;
                root.screenState.utilities = false;
                Nexus.WindowFactory.create();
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
