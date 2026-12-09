pragma ComponentBehavior: Bound

import QtQuick
import QtMultimedia
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.services
import qs.utils

// The profile banner: the wallpaper, or the image, GIF or video picked for it
// (sidebarBanner / sidebarBannerPath). Moving ones are turned once into a small
// looping mp4 in the cache. Used by the sidebar header and Configurações.
Item {
    id: root

    // Plays the moving banner only while this is true.
    property bool active: true
    property real sourceScale: 1.5

    readonly property bool custom: ShellExtras.sidebarBanner === "custom" && ShellExtras.sidebarBannerPath !== ""
    readonly property string customPath: ShellExtras.sidebarBannerPath
    readonly property bool customMoves: custom && (Images.isVideo(customPath.toLowerCase()) || customPath.toLowerCase().endsWith(".gif"))
    readonly property string cacheDir: `${Paths.cache}/banner`
    readonly property string cacheFile: customMoves ? `${cacheDir}/${Qt.md5(customPath)}.mp4` : ""
    property bool cacheReady: false

    readonly property string imageSource: {
        if (custom && !customMoves)
            return customPath;
        if (!custom)
            return Wallpapers.getThumbnailPath(Wallpapers.actualCurrent);
        return "";
    }

    onCacheFileChanged: prepareCache()
    Component.onCompleted: prepareCache()

    function prepareCache(): void {
        cacheReady = false;
        if (!customMoves)
            return;
        checkProc.exec(["test", "-s", cacheFile]);
    }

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
                console.warn("[banner] ffmpeg failed for", root.customPath);
        }
    }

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
        sourceSize.width: width * root.sourceScale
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

    MaterialIcon {
        anchors.centerIn: parent
        visible: root.customMoves && !root.cacheReady
        text: "hourglass_top"
        color: Colours.palette.m3onSurfaceVariant
        fontStyle: Tokens.font.icon.large
    }
}
