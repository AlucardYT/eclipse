pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Eclipse.Config
import qs.components
import qs.services
import qs.utils
import qs.modules.bar.components.status

StyledRect {
    id: root

    property color colour: Colours.palette.m3secondary
    readonly property alias items: iconColumn

    readonly property bool isHorizontal: Config.bar.position === "top" || Config.bar.position === "bottom"
    readonly property int spacing: Tokens.spacing.medium / 2
    readonly property font iconFont: Tokens.font.icon.medium

    // Index of the first/last entry that isn't collapsed, for edge margin gating
    readonly property int firstPresent: {
        const values = model.values;
        for (let i = 0; i < values.length; i++)
            if (!collapsed(values[i]))
                return i;
        return -1;
    }
    readonly property int lastPresent: {
        const values = model.values;
        for (let i = values.length - 1; i >= 0; i--)
            if (!collapsed(values[i]))
                return i;
        return -1;
    }

    // Entries that can shrink to nothing, spacing included
    function collapsed(entry: var): bool {
        if (entry.id === "lockStatus")
            return !Hypr.capsLock && !Hypr.numLock;
        // PC sem adaptador Bluetooth: o ícone some (volta se aparecer um)
        if (entry.id === "bluetooth")
            return !Bluetooth.defaultAdapter; // qmllint disable unresolved-type
        return false;
    }

    color: Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full

    clip: true
    implicitWidth: isHorizontal ? (iconColumn.implicitWidth + Tokens.padding.medium * 2) : Tokens.sizes.bar.innerWidth
    implicitHeight: isHorizontal ? Tokens.sizes.bar.innerWidth : (iconColumn.implicitHeight + Tokens.padding.medium * 2)

    GridLayout {
        id: iconColumn

        anchors.left: parent.left
        anchors.right: isHorizontal ? undefined : parent.right
        anchors.bottom: isHorizontal ? undefined : parent.bottom
        anchors.verticalCenter: isHorizontal ? parent.verticalCenter : undefined
        anchors.bottomMargin: isHorizontal ? 0 : Tokens.padding.medium
        anchors.leftMargin: isHorizontal ? Tokens.padding.medium : 0

        columns: isHorizontal ? -1 : 1
        rows: isHorizontal ? 1 : -1
        flow: isHorizontal ? GridLayout.LeftToRight : GridLayout.TopToBottom

        columnSpacing: 0
        rowSpacing: 0

        Repeater {
            model: ScriptModel {
                id: model

                values: root.Config.bar.statusIcons.values.filter(e => e.enabled)
            }

            DelegateChooser {
                role: "id"

                DelegateChoice {
                    roleValue: "lockStatus"
                    delegate: EntryWrapper {
                        LockStatus {
                            colour: root.colour
                            iconFont: root.iconFont
                            parentSpacing: root.spacing
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "audio"
                    delegate: EntryWrapper {
                        margin: Tokens.spacing.extraSmall / 2

                        MaterialIcon {
                            animate: true
                            text: Icons.getVolumeIcon(Audio.volume, Audio.muted)
                            color: root.colour
                            fontStyle: root.iconFont
                            fill: 1
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "microphone"
                    delegate: EntryWrapper {
                        margin: Tokens.spacing.extraSmall / 2

                        MaterialIcon {
                            animate: true
                            text: Icons.getMicVolumeIcon(Audio.sourceVolume, Audio.sourceMuted)
                            color: root.colour
                            fontStyle: root.iconFont
                            fill: 1
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "kbLayout"
                    delegate: EntryWrapper {
                        StyledText {
                            animate: true
                            text: Hypr.kbLayout
                            color: root.colour
                            font: Tokens.font.mono.medium
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "network"
                    delegate: EntryWrapper {
                        MaterialIcon {
                            animate: true
                            text: Nmcli.activeEthernet ? "cable" : Nmcli.active ? Icons.getNetworkIcon(Nmcli.active.strength ?? 0) : "wifi_off"
                            color: root.colour
                            fontStyle: root.iconFont
                            fill: 1
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "bluetooth"
                    delegate: EntryWrapper {
                        visible: present
                        BluetoothStatus {
                            colour: root.colour
                            iconFont: root.iconFont
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "battery"
                    delegate: EntryWrapper {
                        BatteryStatus {
                            colour: root.colour
                            iconFont: root.iconFont
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "peripheralBattery"
                    delegate: EntryWrapper {
                        PeripheralBatteryStatus {
                            colour: root.colour
                            iconFont: root.iconFont
                        }
                    }
                }
                DelegateChoice {
                    roleValue: "notifications"
                    delegate: EntryWrapper {
                        NotificationsStatus {
                            colour: root.colour
                            iconFont: root.iconFont
                        }
                    }
                }
            }
        }

        // Plugin Tailscale (Nexus › Plugins): no fim dos ícones de status, com popout próprio
        Loader {
            readonly property string name: "tailscale"

            Layout.topMargin: root.isHorizontal ? 0 : root.spacing
            Layout.leftMargin: root.isHorizontal ? root.spacing : 0
            Layout.alignment: root.isHorizontal ? Qt.AlignVCenter : Qt.AlignHCenter
            active: ShellExtras.pluginTailscale
            visible: active

            sourceComponent: TailscaleStatus {
                colour: root.colour
                iconFont: root.iconFont
            }
        }
    }

    component EntryWrapper: Item {
        required property var modelData
        required property int index
        property int margin: root.spacing / 2
        readonly property bool present: !root.collapsed(modelData)
        property real topGap: present && index !== root.firstPresent ? margin : 0
        property real bottomGap: present && index !== root.lastPresent ? margin : 0
        property real leftGap: present && index !== root.firstPresent ? margin : 0
        property real rightGap: present && index !== root.lastPresent ? margin : 0
        default property Item item
        property string name: modelData.id.toLowerCase()

        Layout.topMargin: root.isHorizontal ? 0 : Math.round(topGap)
        Layout.bottomMargin: root.isHorizontal ? 0 : Math.round(bottomGap)
        Layout.leftMargin: root.isHorizontal ? Math.round(leftGap) : 0
        Layout.rightMargin: root.isHorizontal ? Math.round(rightGap) : 0
        Layout.alignment: root.isHorizontal ? Qt.AlignVCenter : Qt.AlignHCenter

        implicitWidth: item?.implicitWidth ?? 0
        implicitHeight: item?.implicitHeight ?? 0

        children: item

        Behavior on topGap {
            Anim {
                type: Anim.SlowEffects
            }
        }

        Behavior on bottomGap {
            Anim {
                type: Anim.SlowEffects
            }
        }

        Behavior on leftGap {
            Anim {
                type: Anim.SlowEffects
            }
        }

        Behavior on rightGap {
            Anim {
                type: Anim.SlowEffects
            }
        }
    }
}
