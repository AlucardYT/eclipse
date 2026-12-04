pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Eclipse.Components
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.components.images
import qs.services
import qs.i18n

Item {
    id: root

    required property PopoutState popouts

    readonly property MprisPlayer player: Players.active
    readonly property real trackLength: Players.lengthOf(player)
    readonly property bool hasLength: trackLength > 0
    readonly property string artUrl: Players.getArtUrl(player)

    readonly property PwNode playerStream: Audio.streams.find(s => {
        const identity = root.player?.identity?.toLowerCase() ?? "";
        const entry = (root.player?.entry ?? "").toString().toLowerCase();
        if (!identity && !entry) return false;
        const streamName = Audio.getStreamName(s).toLowerCase();
        const binary = (s.properties["application.process.binary"] ?? "").toString().toLowerCase();
        const appName = (s.properties["app.name"] ?? "").toString().toLowerCase();
        const playerNames = [identity, entry].filter(n => n);
        const streamNames = [streamName, binary, appName].filter(n => n);
        return streamNames.some(sn => playerNames.some(pn => sn.includes(pn) || pn.includes(sn)));
    }) || null
    readonly property real currentVolume: (Players.supportsAppVolume(root.player) && typeof root.player?.volume !== "undefined" && root.player?.volume !== null) ? root.player.volume : (root.playerStream ? Audio.getStreamVolume(root.playerStream) : Audio.volume)

    function setVolume(v: real): void {
        const clamped = Math.max(0, Math.min(1, v));
        if (Players.supportsAppVolume(root.player) && root.player && typeof root.player.volume !== "undefined")
            root.player.volume = clamped;
        else if (root.playerStream)
            Audio.setStreamVolume(root.playerStream, clamped);
        else
            Audio.setVolume(clamped);
    }

    function timeStr(seconds: real): string {
        if (seconds < 0 || isNaN(seconds))
            return "--:--";
        const hours = Math.floor(seconds / 3600);
        const mins = Math.floor((seconds % 3600) / 60);
        const secs = Math.floor(seconds % 60).toString().padStart(2, "0");
        return hours > 0 ? `${hours}:${mins.toString().padStart(2, "0")}:${secs}` : `${mins}:${secs}`;
    }

    readonly property int artSize: 96

    implicitWidth: 500
    implicitHeight: artSize + Tokens.padding.large * 2

    Timer {
        running: root.visible && (root.player?.isPlaying ?? false)
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    StyledClippingRect {
        id: card

        anchors.fill: parent
        radius: Tokens.rounding.large
        color: Colours.palette.m3surfaceContainerHigh

        Image {
            id: backdrop

            anchors.fill: parent
            source: root.artUrl
            sourceSize.width: 200
            sourceSize.height: 200
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: false
        }

        MultiEffect {
            anchors.fill: parent
            source: backdrop
            visible: backdrop.status === Image.Ready
            blurEnabled: true
            blurMax: 64
            blur: 1
            saturation: 0.2
            autoPaddingEnabled: false
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Colours.palette.m3surfaceContainer, backdrop.status === Image.Ready ? 0.6 : 1)
        }

        CustomMouseArea {
            anchors.fill: parent
            onWheel: event => {
                if (event.angleDelta.y > 0)
                    root.setVolume(root.currentVolume + 0.05);
                else if (event.angleDelta.y < 0)
                    root.setVolume(root.currentVolume - 0.05);
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.large
            spacing: Tokens.spacing.large

            StyledClippingRect {
                Layout.preferredWidth: root.artSize
                Layout.preferredHeight: root.artSize
                radius: Tokens.rounding.large
                color: Colours.palette.m3surfaceContainerHighest

                MaterialIcon {
                    anchors.centerIn: parent
                    visible: !root.artUrl
                    text: "music_note"
                    fontStyle: Tokens.font.icon.size(36).build()
                    color: Colours.palette.m3onSurfaceVariant
                }

                FadeImage {
                    anchors.fill: parent
                    source: root.artUrl
                    visible: !!root.artUrl
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle || Tr.tr("No media")
                    font: Tokens.font.title.medium
                    color: Colours.palette.m3onSurface
                    elide: Text.ElideRight
                    animate: true
                }

                StyledText {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.extraSmall
                    visible: text.length > 0
                    text: root.player?.trackArtist ?? ""
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                    animate: true
                }

                StyledSlider {
                    id: seek

                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.medium
                    value: root.player && root.hasLength ? Math.min(1, root.player.position / root.trackLength) : 0
                    enabled: dragging || ((root.player?.canSeek ?? false) && root.hasLength)
                    wavy: true
                    animateWave: root.player?.isPlaying ?? false
                    waveFrequency: 4
                    waveDuration: 2000
                    interactionOnMove: false
                    onInteraction: value => {
                        if (root.player?.canSeek && root.player?.positionSupported)
                            root.player.position = value * root.trackLength;
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: Tokens.spacing.extraSmall

                    StyledText {
                        text: seek.dragging ? root.timeStr(seek.pos * root.trackLength) : root.timeStr(root.player?.position ?? -1)
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.small
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    StyledText {
                        text: root.hasLength ? root.timeStr(root.trackLength) : "--:--"
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.small
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: Tokens.spacing.small

                IconButton {
                    type: IconButton.Text
                    icon: "skip_previous"
                    font: Tokens.font.icon.large
                    disabled: !root.player?.canGoPrevious
                    onClicked: root.player?.previous()
                }

                IconButton {
                    icon: root.player?.isPlaying ? "pause" : "play_arrow"
                    shapeMorph: true
                    checked: root.player?.isPlaying ?? false
                    font: Tokens.font.icon.large
                    implicitWidth: 50
                    implicitHeight: 50
                    disabled: !root.player?.canTogglePlaying
                    onClicked: root.player?.togglePlaying()
                }

                IconButton {
                    type: IconButton.Text
                    icon: "skip_next"
                    font: Tokens.font.icon.large
                    disabled: !root.player?.canGoNext
                    onClicked: root.player?.next()
                }
            }
        }

    }
}
