pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    readonly property var excluded: Config.bar.peripheralBatteryExcluded

    implicitWidth: Tokens.sizes.bar.batteryWidth
    spacing: Tokens.spacing.medium

    PopoutHeader {
        text: Tr.tr("Baterias dos dispositivos")
    }

    Surface {
        Layout.fillWidth: true
        implicitHeight: deviceLayout.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        clip: true

        ColumnLayout {
            id: deviceLayout

            width: parent.width - Tokens.padding.medium * 2
            x: Tokens.padding.medium
            y: Tokens.padding.medium
            spacing: Tokens.spacing.small

            Repeater {
                model: ScriptModel {
                    values: UPower.devices.values.filter(d => !d.isLaptopBattery && d.type !== UPowerDeviceType.LinePower && d.isPresent && !root.excluded.some(e => e === d.model || e === d.nativePath)) // qmllint disable unresolved-type
                }

                RowLayout {
                    id: peripheralRow

                    required property UPowerDevice modelData

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    MaterialIcon {
                        text: {
                            const t = peripheralRow.modelData.type;
                            if (t === UPowerDeviceType.Mouse || t === UPowerDeviceType.Touchpad)
                                return "mouse";
                            if (t === UPowerDeviceType.Keyboard)
                                return "keyboard";
                            if (t === UPowerDeviceType.Headset || t === UPowerDeviceType.Headphones)
                                return "headphones";
                            if (t === UPowerDeviceType.GamingInput)
                                return "sports_esports";
                            if (t === UPowerDeviceType.Pen)
                                return "stylus";
                            if (t === UPowerDeviceType.Speakers || t === UPowerDeviceType.OtherAudio)
                                return "speaker";
                            if (t === UPowerDeviceType.Phone)
                                return "smartphone";
                            return "battery_full";
                        }
                        color: Colours.palette.m3onSurfaceVariant
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: peripheralRow.modelData.model || Tr.tr("Dispositivo")
                        elide: Text.ElideRight
                    }

                    StyledText {
                        text: `${Math.round(peripheralRow.modelData.percentage * 100)}%`
                        color: peripheralRow.modelData.percentage > 0.2 ? Colours.palette.m3primary : Colours.palette.m3error
                        font: Tokens.font.label.medium
                    }
                }
            }
        }
    }
}
