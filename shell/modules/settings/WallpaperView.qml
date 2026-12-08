import QtQuick
import QtMultimedia
import qs.services

Item {
    id: root

    property string path: Wallpapers.actualCurrent
    property int sourceWidth: 1280
    property bool playing: true
    readonly property bool video: Wallpapers.isVideo(path)

    Image {
        anchors.fill: parent
        source: root.path ? `file://${Wallpapers.getThumbnailPath(root.path)}` : ""
        sourceSize.width: root.sourceWidth
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MediaPlayer {
        id: player

        source: root.video && root.playing ? `file://${root.path}` : ""
        loops: MediaPlayer.Infinite
        videoOutput: videoOut
        autoPlay: true
        onSourceChanged: if (source != "")
            play()
        onMediaStatusChanged: if (mediaStatus === MediaPlayer.LoadedMedia && playbackState !== MediaPlayer.PlayingState)
            play()
    }

    VideoOutput {
        id: videoOut

        anchors.fill: parent
        visible: root.video && root.playing && player.playbackState === MediaPlayer.PlayingState && player.position > 0
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
