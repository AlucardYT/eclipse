import QtQuick
import Quickshell
import Caelestia
import Caelestia.Config
import Caelestia.Models
import qs.components
import qs.components.effects
import qs.components.images
import qs.services
import qs.utils
import Quickshell.Io
import qs.i18n

Item {
    id: root

    required property FileSystemEntry modelData
    required property ScreenState screenState

    scale: 0.5
    opacity: 0
    z: PathView.z ?? 0 // qmllint disable missing-property

    Component.onCompleted: {
        scale = Qt.binding(() => PathView.isCurrentItem ? 1 : PathView.onPath ? 0.8 : 0);
        opacity = Qt.binding(() => PathView.onPath ? 1 : 0);
    }

    // project.json do Wallpaper Engine (null para imagens comuns)
    readonly property var weProject: {
        if (modelData.name !== "project.json") return null;
        try {
            return JSON.parse(CUtils.readFile(modelData.path)) || {};
        } catch (e) {
            return {};
        }
    }
    // O linux-wallpaperengine só roda "scene" e "video"; presets (sem tipo) e "web" fecham na hora
    readonly property bool weIncompatible: {
        if (!weProject) return false;
        const type = String(weProject.type || "").toLowerCase();
        return type !== "scene" && type !== "video";
    }

    // Selo no canto da miniatura: tipo do wallpaper
    readonly property var badge: {
        if (weProject) {
            const type = String(weProject.type || "").toLowerCase();
            if (type === "scene")
                return { icon: "auto_awesome", text: Tr.tr("Cena") };
            if (type === "video")
                return { icon: "smart_display", text: Tr.tr("Vídeo") };
            return null;
        }
        const ext = String(modelData.name).split(".").pop().toUpperCase();
        if (Images.isVideo(modelData.name))
            return { icon: "smart_display", text: ext };
        return { icon: ext === "GIF" ? "gif_box" : "image", text: ext };
    }

    implicitWidth: image.width + Tokens.padding.medium * 2
    implicitHeight: image.height + (label.visible ? label.height + Tokens.spacing.extraSmall : 0) + Tokens.padding.large + Tokens.padding.medium

    Process {
        id: thumbGenerator
        // Caminhos como argumentos ($1/$2), nunca colados no script: nome de arquivo com
        // aspas ou $(...) executava comandos
        command: ["sh", "-c", 'mkdir -p "$(dirname "$2")" && ffmpeg -nostdin -loglevel error -i "$1" -vframes 1 -q:v 2 "$2" -y', "sh", root.modelData.path, thumbImg.path.toString().replace("file://", "")]
        onExited: {
            let oldSource = thumbImg.path;
            thumbImg.path = "";
            thumbImg.path = oldSource;
        }
    }

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: {
            if (root.weIncompatible) return;
            Wallpapers.setWallpaper(root.modelData.path);
            root.screenState.launcher = false;
        }
    }

    Elevation {
        anchors.fill: image
        radius: image.radius
        opacity: root.PathView.isCurrentItem ? 1 : 0
        level: 4

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    StyledClippingRect {
        id: image

        anchors.horizontalCenter: parent.horizontalCenter
        y: Tokens.padding.large
        color: Colours.tPalette.m3surfaceContainer
        radius: Tokens.rounding.large

        implicitWidth: Tokens.sizes.launcher.wallpaperWidth
        implicitHeight: implicitWidth / 16 * 9

        MaterialIcon {
            anchors.centerIn: parent
            text: "image"
            color: Colours.tPalette.m3outline
            fontStyle: Tokens.font.icon.builders.extraLarge.scale(2).weight(Font.DemiBold).build()
            visible: thumbImg.status !== Image.Ready
        }

        CachingImage {
            id: thumbImg
            anchors.fill: parent
            path: Wallpapers.getThumbnailPath(root.modelData.path)
            smooth: !root.PathView.view.moving
            sourceSize: {
                const dpr = (QsWindow.window as QsWindow)?.devicePixelRatio ?? 1;
                return Qt.size(image.implicitWidth * dpr, image.implicitHeight * dpr);
            }
            onStatusChanged: {
                if (status === Image.Error && Images.isVideo(root.modelData.name)) {
                    if (!thumbGenerator.running) {
                        thumbGenerator.running = true;
                    }
                }
            }
        }
    }

    StyledRect {
        z: 2
        anchors.top: image.top
        anchors.left: image.left
        anchors.margins: Tokens.spacing.small
        visible: root.badge !== null

        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.8)
        radius: Tokens.rounding.small
        implicitWidth: badgeRow.implicitWidth + Tokens.padding.small * 2
        implicitHeight: badgeRow.implicitHeight + Tokens.padding.extraSmall * 2

        Row {
            id: badgeRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: root.badge?.icon ?? ""
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3onSurface
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.badge?.text ?? ""
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurface
            }
        }
    }

    // Aviso de wallpaper incompatível por cima da miniatura
    StyledClippingRect {
        anchors.fill: image
        radius: image.radius
        visible: root.weIncompatible
        color: Qt.alpha(Colours.palette.m3error, 0.55)

        Column {
            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "block"
                color: Colours.palette.m3onError
                fontStyle: Tokens.font.icon.builders.extraLarge.scale(1.5).weight(Font.DemiBold).build()
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Tr.tr("Incompatível")
                color: Colours.palette.m3onError
                font: Tokens.font.label.medium
            }
        }
    }

    StyledText {
        id: label

        anchors.top: image.bottom
        anchors.topMargin: Tokens.spacing.extraSmall
        anchors.horizontalCenter: parent.horizontalCenter

        width: image.width - Tokens.padding.medium * 2
        // Nome do arquivo fica oculto; só os do Wallpaper Engine mostram o título
        visible: root.weProject !== null
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        renderType: Text.QtRendering
        color: root.weIncompatible ? Colours.palette.m3error : Colours.palette.m3onSurface
        text: {
            if (root.weProject) {
                if (root.weProject.title) return root.weProject.title;
                return root.modelData.path.split('/').slice(-2, -1)[0];
            }
            return root.modelData.name;
        }
        font: Tokens.font.label.medium
    }

    Behavior on scale {
        Anim {}
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }
}
