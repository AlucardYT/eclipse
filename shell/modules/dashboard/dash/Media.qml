pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Components
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.widgets
import qs.services
import qs.i18n

Item {
    id: root

    readonly property var player: Players.active
    readonly property real trackLength: Players.lengthOf(player)
    readonly property bool hasLength: trackLength > 0
    readonly property string titleText: (player?.trackTitle ?? Tr.tr("No media")) || Tr.tr("Unknown title")
    readonly property string artistText: player ? (player.trackArtist || Tr.tr("Unknown artist")) : ""
    readonly property string albumText: {
        const album = player?.trackAlbum ?? "";
        return album && album !== player?.trackTitle && album !== player?.trackArtist ? album : "";
    }

    function timeStr(seconds: real): string {
        if (seconds < 0 || isNaN(seconds))
            return "--:--";
        const hours = Math.floor(seconds / 3600);
        const mins = Math.floor((seconds % 3600) / 60);
        const secs = Math.floor(seconds % 60).toString().padStart(2, "0");
        return hours > 0 ? `${hours}:${mins.toString().padStart(2, "0")}:${secs}` : `${mins}:${secs}`;
    }

    function cyclePlayer(): void {
        const list = Players.list;
        if (list.length < 2)
            return;
        const i = list.indexOf(player);
        Players.manualActive = list[(i + 1) % list.length];
    }

    anchors.top: parent.top
    anchors.bottom: parent.bottom
    implicitWidth: Tokens.sizes.dashboard.mediaWidth

    Timer {
        running: root.visible && (root.player?.isPlaying ?? false)
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    ServiceRef {
        service: root.visible ? Audio.beatTracker : null
    }

    ColumnLayout {
        id: column

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        spacing: 0

        StyledRect {
            id: source

            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: column.width
            implicitWidth: sourceRow.implicitWidth + Tokens.padding.medium * 2
            implicitHeight: sourceRow.implicitHeight + Tokens.padding.extraSmall * 2
            radius: Tokens.rounding.full
            color: Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)
            visible: root.player !== null

            StateLayer {
                radius: source.radius
                disabled: Players.list.length < 2
                onClicked: root.cyclePlayer()
            }

            RowLayout {
                id: sourceRow

                anchors.centerIn: parent
                width: Math.min(implicitWidth, column.width - Tokens.padding.medium * 2)
                spacing: Tokens.spacing.extraSmall

                MaterialIcon {
                    text: root.player?.isPlaying ? "graphic_eq" : "music_note"
                    color: Colours.palette.m3primary
                    font: Tokens.font.icon.builders.small.weight(Font.Medium).build()
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Players.getIdentity(root.player)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                    elide: Text.ElideRight
                }

                MaterialIcon {
                    visible: Players.list.length > 1
                    text: "swap_horiz"
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.icon.builders.small.weight(Font.Medium).build()
                }
            }
        }

        CoverArt {
            id: cover

            Layout.topMargin: Tokens.spacing.medium
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.round(column.width * 0.8)
            Layout.preferredHeight: Layout.preferredWidth
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            Layout.fillWidth: true
            animate: true
            horizontalAlignment: Text.AlignHCenter
            text: root.titleText
            color: Colours.palette.m3primary
            font: Tokens.font.title.small
            wrapMode: ShellExtras.mediaFullTitle ? Text.Wrap : Text.NoWrap
            maximumLineCount: ShellExtras.mediaFullTitle ? 2 : 1
            elide: Text.ElideRight
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.extraSmall
            Layout.fillWidth: true
            visible: text.length > 0
            animate: true
            horizontalAlignment: Text.AlignHCenter
            text: root.artistText
            color: Colours.palette.m3secondary
            elide: Text.ElideRight
        }

        StyledText {
            Layout.fillWidth: true
            visible: text.length > 0
            animate: true
            horizontalAlignment: Text.AlignHCenter
            text: root.albumText
            color: Colours.palette.m3outline
            font: Tokens.font.body.small
            elide: Text.ElideRight
        }

        StyledSlider {
            id: seek

            Layout.topMargin: Tokens.spacing.medium
            Layout.fillWidth: true
            value: root.player && root.hasLength ? Math.min(1, root.player.position / root.trackLength) : 0
            enabled: dragging || ((root.player?.canSeek ?? false) && root.hasLength)
            wavy: ShellExtras.mediaWavyProgress
            animateWave: wavy && (root.player?.isPlaying ?? false)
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
            spacing: 0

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

        ButtonRow {
            Layout.topMargin: Tokens.spacing.small
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall

            IconButton {
                type: IconButton.Tonal
                icon: "skip_previous"
                isRound: true
                shapeMorph: true
                disabled: !root.player?.canGoPrevious
                onClicked: root.player?.previous()
            }

            IconButton {
                fillWidth: true
                icon: root.player?.isPlaying ? "pause" : "play_arrow"
                isRound: true
                shapeMorph: true
                checked: root.player?.isPlaying ?? false
                disabled: !root.player?.canTogglePlaying
                onClicked: root.player?.togglePlaying()
            }

            IconButton {
                type: IconButton.Tonal
                icon: "skip_next"
                isRound: true
                shapeMorph: true
                disabled: !root.player?.canGoNext
                onClicked: root.player?.next()
            }
        }
    }

    Item {
        id: bongocat

        anchors.top: column.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.spacing.small
        anchors.bottomMargin: Tokens.padding.large
        anchors.leftMargin: Tokens.padding.extraLargeIncreased
        anchors.rightMargin: Tokens.padding.extraLargeIncreased
        visible: height > Tokens.sizes.dashboard.mediaWidth / 5

        BongoCat {
            anchors.fill: parent
            visible: !Config.dashboard.useMediaShapes
            colorizar: Config.dashboard.colorizeMediaGif
        }

        MediaShapes {
            anchors.fill: parent
            visible: Config.dashboard.useMediaShapes
        }
    }
}
