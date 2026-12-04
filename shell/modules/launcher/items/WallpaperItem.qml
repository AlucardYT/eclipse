import QtQuick
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Models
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

    readonly property var weProject: {
        if (modelData.name !== "project.json") return null;
        try {
            return JSON.parse(CUtils.readFile(modelData.path)) || {};
        } catch (e) {
            return {};
        }
    }
    readonly property bool weIncompatible: {
        if (!weProject) return false;
        const type = String(weProject.type || "").toLowerCase();
        return type !== "scene" && type !== "video";
    }

    readonly property var badge: {
        if (weProject) {
            const type = String(weProject.type || "").toLowerCase();
            if (type === "scene")
                return { icon: "auto_awesome", text: Tr.tr("Scene") };
            if (type === "video")
                return { icon: "smart_display", text: Tr.tr("Video") };
            return null;
        }
        const ext = String(modelData.name).split(".").pop().toUpperCase();
        if (Images.isVideo(modelData.name))
            return { icon: "smart_display", text: ext };
        return { icon: ext === "GIF" ? "gif_box" : "image", text: ext };
    }

    readonly property string origin: Wallpapers.originOf(modelData)

    ColorQuantizer {
        id: quantizer

        source: thumbImg.status === Image.Ready && thumbImg.path ? "file://" + thumbImg.path : ""
        depth: 5
        rescaleSize: 64
    }

    readonly property var palette: {
        const picked = [];
        const score = c => c.hsvSaturation * 0.7 + c.hsvValue * 0.3;
        const lit = quantizer.colors.filter(c => c.hsvValue > 0.18);
        const ranked = (lit.length >= 2 ? lit : [...quantizer.colors]).sort((a, b) => score(b) - score(a));
        for (const c of ranked) {
            if (picked.every(p => Math.abs(p.hsvHue - c.hsvHue) + Math.abs(p.hsvValue - c.hsvValue) > 0.12))
                picked.push(c);
            if (picked.length === 4)
                break;
        }
        return picked;
    }

    scale: 0.5
    opacity: 0
    z: PathView.z ?? 0 // qmllint disable missing-property

    implicitWidth: image.width + Tokens.padding.medium * 2
    implicitHeight: image.height + (label.visible ? label.height + Tokens.spacing.extraSmall : 0) + Tokens.padding.large + Tokens.padding.medium

    Component.onCompleted: {
        scale = Qt.binding(() => PathView.isCurrentItem ? 1 : PathView.onPath ? 0.8 : 0);
        opacity = Qt.binding(() => PathView.onPath ? 1 : 0);
    }

    Process {
        id: thumbGenerator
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

    SurfaceClip {
        id: image

        accentRim: root.PathView.isCurrentItem

        anchors.horizontalCenter: parent.horizontalCenter
        y: Tokens.padding.large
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

    StyledRect {
        z: 2
        anchors.top: image.top
        anchors.right: image.right
        anchors.margins: Tokens.spacing.small

        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.8)
        radius: Tokens.rounding.small
        implicitWidth: originText.implicitWidth + Tokens.padding.small * 2
        implicitHeight: originText.implicitHeight + Tokens.padding.extraSmall * 2

        StyledText {
            id: originText

            anchors.centerIn: parent
            text: root.origin
            font: Tokens.font.label.small
            color: Colours.palette.m3onSurface
        }
    }

    StyledRect {
        z: 2
        anchors.bottom: image.bottom
        anchors.left: image.left
        anchors.margins: Tokens.spacing.small
        visible: root.palette.length > 0

        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.8)
        radius: Tokens.rounding.full
        implicitWidth: swatches.implicitWidth + Tokens.padding.extraSmall * 2
        implicitHeight: swatches.implicitHeight + Tokens.padding.extraSmall * 2

        Row {
            id: swatches

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            Repeater {
                model: root.palette

                Rectangle {
                    required property color modelData

                    width: 12
                    height: 12
                    radius: 6
                    color: modelData
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3onSurface, 0.25)
                }
            }
        }
    }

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
                text: Tr.tr("Incompatible")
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
