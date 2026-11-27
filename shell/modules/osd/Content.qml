pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root

    required property Brightness.Monitor monitor
    required property ScreenState screenState

    required property real volume
    required property bool muted
    required property real sourceVolume
    required property bool sourceMuted
    required property real brightness
    required property bool expanded

    signal toggleExpanded

    // One entry per app playing audio (an app can own several streams)
    readonly property var appGroups: {
        const groups = [];
        const index = {};
        for (const node of Audio.streams) {
            const props = node?.properties ?? {};
            if (!node?.audio || props["media.class"] !== "Stream/Output/Audio")
                continue;
            const name = props["application.name"] || node.name || "";
            if (!name || name === "quickshell")
                continue;
            if (!(name in index)) {
                index[name] = groups.length;
                groups.push({
                    name: name,
                    binary: props["application.process.binary"] || "",
                    iconName: props["application.icon-name"] || "",
                    nodes: []
                });
            }
            groups[index[name]].nodes.push(node);
        }
        return groups;
    }

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2
    implicitHeight: row.implicitHeight + Tokens.padding.large * 2

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: root.expanded ? Tokens.spacing.medium : 0

        Behavior on spacing {
            Anim {
                type: Anim.Emphasized
            }
        }

        // Per-app volumes (opened by the "more" button)
        Item {
            Layout.alignment: Qt.AlignBottom
            Layout.preferredWidth: root.expanded ? apps.implicitWidth : 0
            Layout.preferredHeight: layout.implicitHeight
            clip: true
            opacity: root.expanded ? 1 : 0
            visible: opacity > 0

            Behavior on Layout.preferredWidth {
                Anim {
                    type: Anim.Emphasized
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }

            RowLayout {
                id: apps

                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                spacing: Tokens.spacing.medium

                Repeater {
                    model: root.appGroups

                    AppSlider {}
                }

                // Nothing playing
                StyledRect {
                    visible: root.appGroups.length === 0
                    Layout.fillHeight: true
                    implicitWidth: Tokens.sizes.osd.sliderWidth
                    implicitHeight: Tokens.sizes.osd.sliderHeight
                    radius: Tokens.rounding.full
                    color: Colours.layer(Colours.palette.m3surfaceContainer, 2)

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: "music_off"
                        color: Colours.palette.m3outline
                        fontStyle: Tokens.font.icon.medium
                    }
                }
            }
        }

        ColumnLayout {
            id: layout

            Layout.alignment: Qt.AlignBottom
            spacing: Tokens.spacing.medium

            // Toggle per-app volumes
            IconButton {
                Layout.alignment: Qt.AlignHCenter
                type: IconButton.Text
                icon: root.expanded ? "close" : "more_horiz"
                onClicked: root.toggleExpanded()
            }

            // Speaker volume
            CustomMouseArea {
                Layout.alignment: Qt.AlignHCenter

                function onWheel(event: WheelEvent) {
                    if (event.angleDelta.y > 0)
                        Audio.incrementVolume();
                    else if (event.angleDelta.y < 0)
                        Audio.decrementVolume();
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    anchors.fill: parent

                    icon: Icons.getVolumeIcon(value, root.muted)
                    value: root.volume
                    to: GlobalConfig.services.maxVolume
                    onMoved: Audio.setVolume(value)
                }
            }

            // Microphone volume
            WrappedLoader {
                Layout.alignment: Qt.AlignHCenter
                shouldBeActive: Config.osd.enableMicrophone && (!Config.osd.enableBrightness || !root.screenState.session)
                targetWidth: Tokens.sizes.osd.sliderWidth
                targetHeight: Tokens.sizes.osd.sliderHeight

                sourceComponent: CustomMouseArea {
                    function onWheel(event: WheelEvent) {
                        if (event.angleDelta.y > 0)
                            Audio.incrementSourceVolume();
                        else if (event.angleDelta.y < 0)
                            Audio.decrementSourceVolume();
                    }

                    implicitWidth: Tokens.sizes.osd.sliderWidth
                    implicitHeight: Tokens.sizes.osd.sliderHeight

                    FilledSlider {
                        anchors.fill: parent

                        icon: Icons.getMicVolumeIcon(value, root.sourceMuted)
                        value: root.sourceVolume
                        to: GlobalConfig.services.maxVolume
                        onMoved: Audio.setSourceVolume(value)
                    }
                }
            }

            // Brightness
            WrappedLoader {
                Layout.alignment: Qt.AlignHCenter
                shouldBeActive: Config.osd.enableBrightness
                targetWidth: Tokens.sizes.osd.sliderWidth
                targetHeight: Tokens.sizes.osd.sliderHeight

                sourceComponent: CustomMouseArea {
                    function onWheel(event: WheelEvent) {
                        const monitor = root.monitor;
                        if (!monitor)
                            return;
                        if (event.angleDelta.y > 0)
                            monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
                        else if (event.angleDelta.y < 0)
                            monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
                    }

                    implicitWidth: Tokens.sizes.osd.sliderWidth
                    implicitHeight: Tokens.sizes.osd.sliderHeight

                    FilledSlider {
                        anchors.fill: parent

                        icon: HyprSunset.active ? "bedtime" : `brightness_${(Math.round(value * 6) + 1)}`
                        value: root.brightness
                        onMoved: root.monitor?.setBrightness(value)
                        enableIconTap: true
                        onIconTapped: HyprSunset.toggle(5000)
                    }
                }
            }
        }
    }

    component AppSlider: ColumnLayout {
        id: app

        required property var modelData

        readonly property real volume: modelData.nodes.reduce((v, n) => Math.max(v, n?.audio?.volume ?? 0), 0)
        readonly property bool muted: modelData.nodes.every(n => !!n?.audio?.muted)
        readonly property DesktopEntry entry: DesktopEntries.heuristicLookup(modelData.binary || modelData.name)
        readonly property string displayName: entry?.name || modelData.name
        readonly property bool hovered: hover.hovered

        HoverHandler {
            id: hover
        }

        function setVolume(v: real): void {
            for (const n of modelData.nodes)
                Audio.setStreamVolume(n, v);
        }

        Layout.fillHeight: true
        spacing: Tokens.spacing.medium

        IconImage {
            Layout.alignment: Qt.AlignHCenter
            asynchronous: true
            implicitSize: Math.round(Tokens.sizes.osd.sliderWidth * 0.75)
            source: {
                const g = app.modelData;
                return Quickshell.iconPath(app.entry?.icon || g.iconName || g.name.toLowerCase(), "audio-volume-high");
            }
            opacity: app.muted ? 0.5 : 1
        }

        CustomMouseArea {
            Layout.alignment: Qt.AlignHCenter

            function onWheel(event: WheelEvent) {
                const step = GlobalConfig.services.audioIncrement ?? 0.05;
                if (event.angleDelta.y > 0)
                    app.setVolume(app.volume + step);
                else if (event.angleDelta.y < 0)
                    app.setVolume(app.volume - step);
            }

            Layout.fillHeight: true
            implicitWidth: Tokens.sizes.osd.sliderWidth
            implicitHeight: Tokens.sizes.osd.sliderHeight

            FilledSlider {
                id: slider

                anchors.fill: parent

                icon: Icons.getVolumeIcon(value, app.muted)
                value: app.volume
                to: GlobalConfig.services.maxVolume
                onMoved: app.setVolume(value)
                enableIconTap: true
                onIconTapped: {
                    const mute = !app.muted;
                    for (const n of app.modelData.nodes)
                        Audio.setStreamMuted(n, mute);
                }
            }

            // App name written along the bar on hover, recoloured where it crosses the fill
            Item {
                id: nameOverlay

                anchors.fill: slider
                opacity: app.hovered ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }

                // Above the handle: empty track
                AppName {
                    clipY: 0
                    clipHeight: slider.handle.y
                    colour: Colours.palette.m3onSurfaceVariant
                    area: nameOverlay
                    label: app.displayName
                }

                // Below the handle: filled part
                AppName {
                    clipY: slider.handle.y + slider.handle.height
                    clipHeight: nameOverlay.height - clipY
                    colour: Colours.palette.m3onSecondary
                    area: nameOverlay
                    label: app.displayName
                }
            }
        }
    }

    component AppName: Item {
        id: part

        required property real clipY
        required property real clipHeight
        required property color colour
        required property Item area
        required property string label

        y: clipY
        width: part.area.width
        height: Math.max(0, clipHeight)
        clip: true

        Item {
            // Laid out horizontally, then turned to read bottom to top
            x: (part.area.width - width) / 2
            y: (part.area.height - height) / 2 - part.clipY
            width: part.area.height - Tokens.padding.large * 2
            height: part.area.width
            rotation: -90

            StyledText {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: part.label
                color: part.colour
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }
        }
    }

    component WrappedLoader: Loader {
        required property bool shouldBeActive
        property real targetWidth: 0
        property real targetHeight: 0

        asynchronous: true
        Layout.preferredWidth: shouldBeActive ? targetWidth : 0
        Layout.preferredHeight: shouldBeActive ? targetHeight : 0
        opacity: shouldBeActive ? 1 : 0
        active: opacity > 0
        visible: active

        Behavior on Layout.preferredWidth {
            Anim {
                type: Anim.Emphasized
            }
        }

        Behavior on Layout.preferredHeight {
            Anim {
                type: Anim.Emphasized
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }
}
