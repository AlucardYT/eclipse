pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Spotify")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Configuration")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Background")
            subtext: Tr.tr("Render a solid background behind the Spotify widget")
            configNode: root.targetConfig.bar.spotify
            propertyName: "background"
            checked: root.targetConfig.bar.spotify.background
            onToggled: {
                root.targetConfig.bar.spotify.background = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Show visualizer")
            subtext: Tr.tr("Display animated frequency visualizer bars")
            configNode: root.targetConfig.bar.spotify
            propertyName: "showVisualiser"
            checked: root.targetConfig.bar.spotify.showVisualiser
            onToggled: {
                root.targetConfig.bar.spotify.showVisualiser = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Track preview on workspaces")
            subtext: Tr.tr("Show the song and artist in the workspace pill when the track changes")
            checked: Features.on("musicpeek")
            onToggled: Features.set("musicpeek", checked)
        }

        ChipRow {
            label: Tr.tr("Cover shape")
            values: ["cookie", "cookie7", "clover", "flower", "sunny", "burst", "gem", "ghost", "circle"]
            labels: [Tr.tr("Cookie"), Tr.tr("Cookie 7"), Tr.tr("Clover"), Tr.tr("Flower"), Tr.tr("Sun"), Tr.tr("Burst"), Tr.tr("Gem"), Tr.tr("Ghost"), Tr.tr("Circle")]
            current: ShellExtras.barMediaShape
            onPicked: v => ShellExtras.barMediaShape = v
        }

        StepperRow {
            label: Tr.tr("Max title length")
            subtext: Tr.tr("Cut off character count for track title")
            configNode: root.targetConfig.bar.spotify
            propertyName: "maxTitleLength"
            value: root.targetConfig.bar.spotify.maxTitleLength
            from: 5
            to: 100
            stepSize: 1
            onMoved: v => {
                root.targetConfig.bar.spotify.maxTitleLength = v;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Inverted text direction")
            subtext: Tr.tr("Rotate text in the opposite direction when the bar is vertical")
            configNode: root.targetConfig.bar.spotify
            propertyName: "inverted"
            checked: root.targetConfig.bar.spotify.inverted
            onToggled: {
                root.targetConfig.bar.spotify.inverted = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Auto-hide")
            subtext: Tr.tr("Hide the widget when there is no media source available")
            configNode: root.targetConfig.bar.spotify
            propertyName: "autoHide"
            checked: root.targetConfig.bar.spotify.autoHide
            onToggled: {
                root.targetConfig.bar.spotify.autoHide = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Horizontal volume slider")
            subtext: Tr.tr("Volume slider under the playback controls")
            configNode: root.targetConfig.bar.spotify
            propertyName: "horizontalVolume"
            checked: root.targetConfig.bar.spotify.horizontalVolume
            onToggled: {
                root.targetConfig.bar.spotify.horizontalVolume = checked;
                root.targetConfig.save();
            }
        }
    }
}
