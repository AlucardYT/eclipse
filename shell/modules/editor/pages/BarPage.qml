import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.editor.parts

InspectorPage {
    id: root

    readonly property var itemGroups: ({
            workspaces: ["Workspaces"],
            spotify: ["Media"],
            activeWindow: ["Active window"],
            tray: ["System tray"],
            clock: ["Clock"],
            statusIcons: ["Status icons"],
            dock: ["Dock in the bar"],
            github: ["GitHub"]
        })
    readonly property var statusNames: ({
            lockStatus: Tr.tr("Caps and Num Lock"),
            audio: Tr.tr("Volume"),
            microphone: Tr.tr("Microphone"),
            kbLayout: Tr.tr("Keyboard layout"),
            network: Tr.tr("Network"),
            bluetooth: Tr.tr("Bluetooth"),
            battery: Tr.tr("Battery"),
            peripheralBattery: Tr.tr("Device batteries"),
            notifications: Tr.tr("Notifications")
        })
    readonly property string selectedId: {
        const [zone, index] = Editor.barItem.split(":");
        return zone ? (GlobalConfig.bar.entries[zone].values[+index]?.id ?? "") : "";
    }

    Group {
        title: Tr.tr("Position")
        icon: "open_with"

        EdgePicker {
            value: GlobalConfig.bar.position
            onPicked: edge => Settings.set("bar.position", edge)
        }
    }

    Group {
        title: Tr.tr("Items")
        icon: "drag_indicator"
        framed: false

        BarZones {
            id: zones
        }
    }

    Group {
        visible: !!root.itemGroups[root.selectedId]
        title: zones.known[root.selectedId]?.[1] ?? ""
        action: Tr.tr("Close")
        onActionClicked: Editor.barItem = ""

        SchemaRows {
            feature: "bar"
            groups: root.itemGroups[root.selectedId] ?? ["-"]
        }

        OptionRow {
            visible: root.selectedId === "workspaces" || root.selectedId === "activeWindow"
            text: Tr.tr("Song on track change")
            subtext: Tr.tr("Shows the song and artist in the pill when the track changes")

            StyledSwitch {
                checked: Features.on("musicpeek")
                onToggled: Features.set("musicpeek", checked)
            }
        }

        SchemaRows {
            visible: (root.selectedId === "workspaces" || root.selectedId === "activeWindow") && Features.on("musicpeek")
            feature: "musicpeek"
        }

        Repeater {
            model: root.selectedId === "statusIcons" ? GlobalConfig.bar.statusIcons.values : []

            OptionRow {
                required property var modelData
                required property int index

                text: root.statusNames[modelData.id] ?? modelData.id

                StyledSwitch {
                    checked: modelData.enabled
                    onToggled: {
                        GlobalConfig.bar.statusIcons.at(index).enabled = checked;
                        GlobalConfig.save();
                    }
                }
            }
        }
    }

    Group {
        title: Tr.tr("Behaviour")
        icon: "tune"

        SchemaRows {
            feature: "bar"
            groups: ["Behaviour"]
            exclude: ["position"]
        }
    }
}
