pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Mpris
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.services

Item {
    id: root

    required property bool isHorizontal
    required property real originStart
    required property real originLength
    required property bool blocked
    property bool special: false

    readonly property color fill: special ? Colours.palette.m3tertiary : Colours.palette.m3primary
    readonly property color onFill: special ? Colours.palette.m3onTertiary : Colours.palette.m3onPrimary

    readonly property MprisPlayer player: Players.active
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string trackKey: title + "\u0001" + artist

    readonly property real length: isHorizontal ? width : height
    readonly property real thickness: isHorizontal ? height : width

    property bool open: false
    property bool showContent: false
    property int stage: 0
    property bool armed: false
    property string lastKey: ""

    function show(): void {
        if (!armed || !title || blocked || !Features.on("musicpeek"))
            return;
        stage = 0;
        label.text = title;
        label.slide = 0;
        label.opacity = 1;
        open = true;
        closeAnim.stop();
        openAnim.restart();
        holdTimer.interval = Math.round(Settings.get("musicpeek.hold") * 1000);
        holdTimer.restart();
    }

    function hide(): void {
        holdTimer.stop();
        if (!open)
            return;
        open = false;
        openAnim.stop();
        closeAnim.restart();
    }

    onTrackKeyChanged: keyDebounce.restart()
    onBlockedChanged: if (blocked)
        hide()

    Component.onCompleted: armTimer.start()

    Timer {
        id: armTimer

        interval: 2500
        onTriggered: {
            root.lastKey = root.trackKey;
            root.armed = true;
        }
    }

    Timer {
        id: keyDebounce

        interval: 180
        onTriggered: {
            if (root.trackKey === root.lastKey)
                return;
            const sameTitle = root.lastKey.split("\u0001")[0] === root.title;
            root.lastKey = root.trackKey;
            if (sameTitle && root.open)
                return;
            root.show();
        }
    }

    property real progress: 0

    ParallelAnimation {
        id: openAnim

        Anim {
            target: root
            property: "progress"
            to: 1
            type: Anim.DefaultSpatial
        }

        SequentialAnimation {
            PauseAnimation {
                duration: Tokens.anim.durations.small
            }
            PropertyAction {
                target: root
                property: "showContent"
                value: true
            }
        }
    }

    SequentialAnimation {
        id: closeAnim

        PropertyAction {
            target: root
            property: "showContent"
            value: false
        }
        PauseAnimation {
            duration: Tokens.anim.durations.small
        }
        Anim {
            target: root
            property: "progress"
            to: 0
            type: Anim.Emphasized
        }
    }

    Timer {
        id: holdTimer

        onTriggered: {
            if (root.stage === 0 && root.artist) {
                root.stage = 1;
                swap.start();
                interval = Math.round(Settings.get("musicpeek.hold") * 1000);
                restart();
            } else {
                root.hide();
            }
        }
    }

    ServiceRef {
        service: root.progress > 0 ? Audio.cava : null
    }

    StyledRect {
        id: pill

        readonly property real fromStart: root.originStart
        readonly property real fromEnd: root.originStart + Math.max(root.thickness, root.originLength)
        readonly property real start: Math.max(0, fromStart + (0 - fromStart) * root.progress)
        readonly property real end: Math.min(root.length, fromEnd + (root.length - fromEnd) * root.progress)
        readonly property real len: Math.max(root.thickness, end - start)

        x: root.isHorizontal ? start : 0
        y: root.isHorizontal ? 0 : start
        width: root.isHorizontal ? len : root.thickness
        height: root.isHorizontal ? root.thickness : len

        visible: root.progress > 0.001
        radius: Tokens.rounding.full
        color: root.fill
        clip: true

        Item {
            id: frame

            anchors.centerIn: parent
            width: root.isHorizontal ? pill.width : pill.height
            height: root.thickness
            rotation: root.isHorizontal ? 0 : (Config.bar.spotify.inverted ? 270 : 90)

            opacity: root.showContent ? 1 : 0
            scale: root.showContent ? 1 : 0.85

            Item {
                id: cava

                readonly property int bars: 5
                readonly property real barWidth: 3
                readonly property real gap: 2

                anchors.verticalCenter: parent.verticalCenter
                x: Math.round(root.thickness * 0.38)
                width: bars * barWidth + (bars - 1) * gap
                height: Math.round(root.thickness * 0.68)

                Repeater {
                    model: cava.bars

                    Rectangle {
                        id: bar

                        required property int index

                        readonly property var values: Audio.cava?.values ?? []
                        readonly property real level: values.length > 0 ? values[Math.floor(index * values.length / cava.bars)] : 0
                        readonly property real target: root.player?.isPlaying ? Math.max(3, Math.min(cava.height, 3 + level * (cava.height - 3))) : 3

                        property real animHeight: 3

                        x: index * (cava.barWidth + cava.gap)
                        y: Math.round((cava.height - height) / 2)
                        width: cava.barWidth
                        height: Math.round(animHeight)
                        radius: cava.barWidth / 2
                        color: root.onFill

                        Binding {
                            target: bar
                            property: "animHeight"
                            value: bar.target
                        }

                        Behavior on animHeight {
                            NumberAnimation {
                                duration: 60
                                easing.type: Easing.OutQuad
                            }
                        }
                    }
                }
            }

            Item {
                id: textBox

                anchors.left: cava.right
                anchors.leftMargin: Tokens.spacing.small
                anchors.right: parent.right
                anchors.rightMargin: Math.round(root.thickness * 0.42)
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                clip: true

                readonly property real overflow: Math.max(0, label.implicitWidth - width)

                StyledText {
                    id: label

                    property real slide: 0
                    property real shift: 0

                    x: textBox.overflow > 0 ? -shift : Math.round((textBox.width - implicitWidth) / 2)
                    y: Math.round((textBox.height - implicitHeight) / 2 + slide)
                    font.family: Tokens.font.label.large.family
                    font.pointSize: Tokens.font.label.large.pointSize
                    font.weight: Font.DemiBold
                    color: root.onFill

                    onTextChanged: marquee.restart()
                }

                SequentialAnimation {
                    id: marquee

                    running: false
                    loops: Animation.Infinite

                    PropertyAction {
                        target: label
                        property: "shift"
                        value: 0
                    }
                    PauseAnimation {
                        duration: 700
                    }
                    NumberAnimation {
                        target: label
                        property: "shift"
                        to: textBox.overflow
                        duration: Math.max(400, textBox.overflow * 22)
                        easing.type: Easing.InOutSine
                    }
                    PauseAnimation {
                        duration: 900
                    }
                }

                Connections {
                    target: textBox

                    function onOverflowChanged(): void {
                        if (textBox.overflow > 0 && root.open)
                            marquee.restart();
                        else {
                            marquee.stop();
                            label.shift = 0;
                        }
                    }
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }

            Behavior on scale {
                Anim {
                    type: Anim.FastSpatial
                }
            }
        }

        SequentialAnimation {
            id: swap

            ParallelAnimation {
                Anim {
                    target: label
                    property: "slide"
                    to: -root.thickness * 0.6
                    type: Anim.StandardSmall
                    easing: Tokens.anim.standardAccel
                }
                Anim {
                    target: label
                    property: "opacity"
                    to: 0
                    type: Anim.FastEffects
                }
            }
            ScriptAction {
                script: {
                    label.text = root.artist;
                    label.slide = root.thickness * 0.6;
                }
            }
            ParallelAnimation {
                Anim {
                    target: label
                    property: "slide"
                    to: 0
                    type: Anim.FastSpatial
                }
                Anim {
                    target: label
                    property: "opacity"
                    to: 1
                    type: Anim.DefaultEffects
                }
            }
        }
    }
}
