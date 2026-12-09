pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

// A small live picture of what a module does: the wallpaper, the shell around it
// and the module itself drawn from its current settings.
StyledClippingRect {
    id: root

    required property string feature
    property bool active: true
    property Item viewport

    property bool onScreen

    function check(): void {
        if (!visible || height <= 0) {
            onScreen = false;
            return;
        }
        if (!viewport) {
            onScreen = true;
            return;
        }
        const y = mapToItem(viewport, 0, 0).y;
        onScreen = y + height > 0 && y < viewport.height;
    }
    // Holds the picture still (the module overview only plays the one under the pointer).
    property bool still
    readonly property bool live: active && motion && onScreen && !still

    readonly property ShellScreen screen: Quickshell.screens.find(s => s.name === (SettingsUi.targetScreen || SettingsUi.screenName)) ?? Quickshell.screens[0] ?? null
    readonly property bool motion: !Settings.get("appearance.reducedMotion")
    readonly property bool desktop: ["lyrics", "wallpaper", "deskclock", "visualiser", "parallax", "wallbeat", "end4clock", "widgets"].includes(feature)

    // Usable desktop area inside the mini shell, in this item's coordinates.
    readonly property rect area: Qt.rect(mini.offsetX + mini.leftIn * mini.fit, mini.offsetY + mini.topIn * mini.fit, (mini.screenW - mini.leftIn - mini.rightIn) * mini.fit, (mini.screenH - mini.topIn - mini.bottomIn) * mini.fit)

    function s(key: string): var {
        return Settings.get(key);
    }

    // Places a child of `size` on the 3x3 grid named by `pos` ("top-left" … "bottom-right").
    function place(pos: string, w: real, h: real, margin: real): point {
        const p = (pos || "middle-center").split("-");
        const col = p[1] === "left" ? 0 : p[1] === "right" ? 2 : 1;
        const row = p[0] === "top" ? 0 : p[0] === "bottom" ? 2 : 1;
        const x = area.x + margin + (area.width - w - margin * 2) * col / 2;
        const y = area.y + margin + (area.height - h - margin * 2) * row / 2;
        return Qt.point(x, y);
    }

    // Very tall or very wide screens are letterboxed instead of stretching the card.
    onVisibleChanged: check()
    onHeightChanged: check()
    onYChanged: check()
    Component.onCompleted: Qt.callLater(check)

    Connections {
        target: root.viewport

        function onContentYChanged(): void {
            root.check();
        }

        function onContentHeightChanged(): void {
            root.check();
        }

        function onHeightChanged(): void {
            root.check();
        }
    }

    Timer {
        running: root.visible && !root.onScreen
        interval: 400
        repeat: true
        onTriggered: root.check()
    }

    implicitHeight: mini.strip ? Math.round(mini.stripHeight) : Math.round(width * Math.max(0.42, Math.min(0.75, mini.screenH / mini.screenW)))
    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainerHigh

    Item {
        id: wallBox

        anchors.fill: parent
        visible: !mini.strip

        WallpaperView {
            id: wall

            readonly property real zoom: root.feature === "parallax" ? Math.max(1, root.s("parallax.zoom") ?? 1.3) : 1
            readonly property bool vertical: root.feature === "parallax" && root.s("parallax.direction") === "vertical"
            property real t: 0.5

            sourceWidth: 640
            playing: root.live
            width: parent.width * zoom
            height: parent.height * zoom
            x: vertical ? -(width - parent.width) / 2 : -(width - parent.width) * t
            y: vertical ? -(height - parent.height) * t : -(height - parent.height) / 2
            scale: beat.value
            transformOrigin: Item.Center

            SequentialAnimation on t {
                running: root.feature === "parallax" && root.live
                loops: Animation.Infinite

                NumberAnimation {
                    to: 1
                    duration: Math.max(400, root.s("parallax.duration") ?? 400) * 2.5
                    easing.type: Easing.InOutCubic
                }
                PauseAnimation {
                    duration: 700
                }
                NumberAnimation {
                    to: 0
                    duration: Math.max(400, root.s("parallax.duration") ?? 400) * 2.5
                    easing.type: Easing.InOutCubic
                }
                PauseAnimation {
                    duration: 700
                }
            }
        }

        QtObject {
            id: beat

            property real value: 1
            readonly property real strength: root.s("wallbeat.intensity") ?? 0.5

            SequentialAnimation on value {
                running: root.feature === "wallbeat" && root.live
                loops: Animation.Infinite

                NumberAnimation {
                    to: 1 + 0.04 * beat.strength + 0.01
                    duration: 120
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    to: 1
                    duration: 380
                    easing.type: Easing.InQuad
                }
            }
        }
    }

    MiniShell {
        id: mini

        anchors.fill: parent
        screen: root.screen
        backdrop: wallBox
        // Each page shows its own module only: the bar's edge, the dock or the dashboard.
        strip: root.feature === "bar"
        showDash: root.feature === "dashboard" || root.feature === "panels"
        showDock: root.feature === "dock"
        live: root.onScreen
        onPicked: page => SettingsUi.go(page)
    }

    // Desktop lyrics: previous line dimmed, current line with the karaoke fill.
    Item {
        id: lyrics

        readonly property real k: (root.s("lyrics.desktopLyricsScale") ?? 1) * mini.fit * 4.2
        readonly property bool invert: !!root.s("lyrics.desktopLyricsInvertColors")
        readonly property color ink: invert ? "#161616" : "#ffffff"
        readonly property point at: root.place(root.s("lyrics.desktopLyricsPosition"), width, height, 10)

        visible: root.feature === "lyrics"
        x: at.x
        y: at.y
        width: lyricCol.implicitWidth + 16 * k
        height: lyricCol.implicitHeight + 10 * k

        StyledRect {
            anchors.fill: parent
            visible: !!root.s("lyrics.desktopLyricsBackgroundEnabled")
            radius: 8 * lyrics.k
            color: Qt.alpha(lyrics.invert ? "#ffffff" : "#000000", root.s("lyrics.desktopLyricsBackgroundOpacity") ?? 0.5)
        }

        Column {
            id: lyricCol

            anchors.centerIn: parent
            spacing: 2 * lyrics.k
            layer.enabled: !!root.s("lyrics.desktopLyricsShadowEnabled")
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowOpacity: root.s("lyrics.desktopLyricsShadowOpacity") ?? 0.8
                shadowBlur: root.s("lyrics.desktopLyricsShadowBlur") ?? 0.4
                shadowColor: "#000000"
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "I was there when the sky went dark"
                font.family: Tokens.font.title.medium.family
                font.pixelSize: Math.max(5, 9 * lyrics.k)
                color: Qt.alpha(lyrics.ink, 0.5)
            }

            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: current.implicitWidth
                height: current.implicitHeight

                Text {
                    id: current

                    text: "and the stars came out to play"
                    font.family: Tokens.font.title.medium.family
                    font.pixelSize: Math.max(6, 13 * lyrics.k)
                    font.weight: Font.Bold
                    color: Qt.alpha(lyrics.ink, 0.55)
                }

                Item {
                    id: sung

                    property real progress: 0.55

                    width: current.width * progress
                    height: current.height
                    clip: true

                    Text {
                        text: current.text
                        font: current.font
                        color: lyrics.invert ? Colours.palette.m3primary : Colours.palette.m3primaryFixedDim ?? Colours.palette.m3primary
                    }

                    NumberAnimation on progress {
                        running: root.feature === "lyrics" && root.live
                        from: 0.05
                        to: 1
                        duration: 3200
                        loops: Animation.Infinite
                    }
                }
            }
        }
    }

    // Desktop clock and the background visualiser of the "wallpaper" module.
    Item {
        id: clock

        readonly property real k: (root.s("wallpaper.desktopClockScale") ?? 1) * mini.fit * 3
        readonly property bool invert: !!root.s("wallpaper.desktopClockInvertColors")
        readonly property color ink: invert ? "#1a1a1a" : "#ffffff"
        readonly property point at: root.place(root.s("wallpaper.desktopClockPosition"), width, height, 12)

        visible: root.feature === "deskclock" || (root.feature === "wallpaper" && !!root.s("wallpaper.desktopClockEnabled"))
        x: at.x
        y: at.y
        width: clockCol.implicitWidth + 18 * k
        height: clockCol.implicitHeight + 12 * k

        StyledRect {
            anchors.fill: parent
            visible: !!root.s("wallpaper.desktopClockBackgroundEnabled")
            radius: 10 * clock.k
            color: Qt.alpha(clock.invert ? "#ffffff" : "#000000", root.s("wallpaper.desktopClockBackgroundOpacity") ?? 0.5)
        }

        Column {
            id: clockCol

            anchors.centerIn: parent
            layer.enabled: !!root.s("wallpaper.desktopClockShadowEnabled")
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowOpacity: root.s("wallpaper.desktopClockShadowOpacity") ?? 0.8
                shadowBlur: root.s("wallpaper.desktopClockShadowBlur") ?? 0.4
                shadowColor: "#000000"
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2 * clock.k

                Text {
                    text: Time.hourStr
                    font.family: GlobalConfig.appearance.font.clock || "Rubik"
                    font.pixelSize: Math.max(8, 34 * clock.k)
                    font.weight: Font.Bold
                    color: clock.ink
                }
                Text {
                    text: ":"
                    font.family: GlobalConfig.appearance.font.clock || "Rubik"
                    font.pixelSize: Math.max(8, 34 * clock.k)
                    color: Colours.palette.m3primary
                }
                Text {
                    text: Time.minuteStr
                    font.family: GlobalConfig.appearance.font.clock || "Rubik"
                    font.pixelSize: Math.max(8, 34 * clock.k)
                    font.weight: Font.Bold
                    color: clock.ink
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Time.format("dddd, dd MMMM")
                font.pixelSize: Math.max(5, 7 * clock.k)
                font.letterSpacing: 1
                color: Qt.alpha(clock.ink, 0.8)
            }
        }
    }

    Row {
        id: vis

        readonly property int bars: Math.max(4, Math.min(64, root.s("wallpaper.visualiserBars") ?? 32))
        readonly property real gapK: root.s("wallpaper.visualiserSpacing") ?? 1
        property real phase: 0

        visible: root.feature === "visualiser" || (root.feature === "wallpaper" && !!root.s("wallpaper.visualiserEnabled"))
        x: root.area.x + root.area.width * 0.08
        width: root.area.width * 0.84
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height - root.area.y - root.area.height + 4
        spacing: Math.max(1, gapK * 2)
        layer.enabled: !!root.s("wallpaper.visualiserBlur")
        layer.effect: MultiEffect {
            blurEnabled: true
            blur: 0.25
        }

        NumberAnimation on phase {
            running: vis.visible && root.live
            from: 0
            to: Math.PI * 2
            duration: 2600
            loops: Animation.Infinite
        }

        Repeater {
            model: vis.bars

            Rectangle {
                required property int index

                readonly property real wave: 0.5 + 0.5 * Math.sin(index * 0.55 + vis.phase) * Math.cos(index * 0.17 - vis.phase * 0.5)

                anchors.bottom: parent.bottom
                width: Math.max(1, (vis.width - (vis.bars - 1) * vis.spacing) / vis.bars)
                height: 4 + wave * root.area.height * 0.32
                radius: Math.min(width / 2, (root.s("wallpaper.visualiserRounding") ?? 1) * width / 2)
                color: Qt.alpha(Colours.palette.m3primary, 0.75)
            }
        }
    }

    // Over the wallpaper, clear of the bar: at the bottom for the bar strip.
    StyledRect {
        anchors.right: parent.right
        anchors.top: mini.strip ? undefined : parent.top
        anchors.bottom: mini.strip ? parent.bottom : undefined
        anchors.margins: Tokens.padding.small
        visible: root.active
        implicitWidth: liveRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: 22
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surface, 0.75)

        Row {
            id: liveRow

            anchors.centerIn: parent
            spacing: 4

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                radius: 3
                color: Colours.palette.m3primary
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Tr.tr("Live preview")
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurface
            }
        }
    }
}
