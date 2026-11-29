pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

CaelCard {
    id: root

    property real openProgress: {
        const a = Players.active;
        const len = Players.lengthOf(a);
        return len > 0 ? (a.position % len) / len : 0;
    }

    implicitWidth: 200
    implicitHeight: 200
    radius: width / 2

    Timer {
        running: !root.paused && (Players.active?.isPlaying ?? false)
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: Players.active?.positionChanged()
    }

    CircularProgress {
        anchors.centerIn: parent
        implicitSize: root.width - Tokens.padding.medium * 2
        strokeWidth: 8
        value: root.openProgress
        fgColour: Colours.palette.m3primary
        wavy: true
        waveFrequency: 10
        wavePaused: !Players.active?.isPlaying || root.paused
    }

    RoundCover {
        anchors.centerIn: parent
        width: root.width - 52
        height: width
        radiusValue: width / 2
        opacity: 0.85
    }

    IconButton {
        anchors.centerIn: parent
        icon: Players.active?.isPlaying ? "pause" : "play_arrow"
        isRound: true
        shapeMorph: true
        disabled: !Players.active?.canTogglePlaying
        onClicked: Players.active?.togglePlaying()
    }
}
