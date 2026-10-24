import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils

// Um fader vertical (o mesmo FilledSlider do OSD): volume (PipeWire) ou brilho (ddcutil via Brightness)
Card {
    id: root

    required property ShellScreen screen
    property string kind: "volume"
    property real sliderHeight: 300
    readonly property var monitor: Brightness.getMonitorForScreen(screen)

    visible: kind === "volume" || !!monitor
    radius: Tokens.rounding.full
    implicitWidth: Tokens.sizes.osd.sliderWidth + Tokens.padding.medium * 2
    implicitHeight: sliderHeight + Tokens.padding.medium * 2

    CustomMouseArea {
        anchors.centerIn: parent
        implicitWidth: Tokens.sizes.osd.sliderWidth
        implicitHeight: root.sliderHeight

        function onWheel(event: WheelEvent) {
            const up = event.angleDelta.y > 0;
            if (root.kind === "volume") {
                if (up)
                    Audio.incrementVolume();
                else
                    Audio.decrementVolume();
            } else if (root.monitor) {
                root.monitor.setBrightness(root.monitor.brightness + (up ? 1 : -1) * GlobalConfig.services.brightnessIncrement);
            }
        }

        FilledSlider {
            anchors.fill: parent
            icon: root.kind === "volume" ? Icons.getVolumeIcon(value, Audio.muted) : `brightness_${Math.round(value * 6) + 1}`
            value: root.kind === "volume" ? Audio.volume : root.monitor?.brightness ?? 0
            to: root.kind === "volume" ? GlobalConfig.services.maxVolume : 1
            onMoved: {
                if (root.kind === "volume")
                    Audio.setVolume(value);
                else
                    root.monitor?.setBrightness(value);
            }
        }
    }
}
