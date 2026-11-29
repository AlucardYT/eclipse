pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Inicialização: apps que abrem ao entrar na sessão, intro e tela de bloqueio.
// Tudo fica em ~/.config/eclipse/extras.json (ver services/ShellExtras.qml).
PageBase {
    id: root

    title: Tr.tr("Startup")

    function entryFor(item: var): var {
        return item?.id ? DesktopEntries.heuristicLookup(item.id) : null;
    }

    function setItems(list: var): void {
        ShellExtras.autostart = list;
    }

    function addApp(appId: string): void {
        const list = [...(ShellExtras.autostart ?? [])];
        if (list.some(i => i.id === appId))
            return;
        const e = DesktopEntries.heuristicLookup(appId);
        list.push({
            name: e?.name ?? appId,
            id: appId,
            enabled: true
        });
        setItems(list);
    }

    function addCommand(cmd: string): void {
        cmd = cmd.trim();
        if (!cmd)
            return;
        const list = [...(ShellExtras.autostart ?? [])];
        list.push({
            name: cmd.split(/\s+/)[0].split("/").pop(),
            command: cmd,
            enabled: true
        });
        setItems(list);
    }

    function setEnabled(index: int, enabled: bool): void {
        const list = [...(ShellExtras.autostart ?? [])];
        list[index] = Object.assign({}, list[index], {
            enabled: enabled
        });
        setItems(list);
    }

    function remove(index: int): void {
        const list = [...(ShellExtras.autostart ?? [])];
        list.splice(index, 1);
        setItems(list);
    }

    ColumnLayout {
        anchors.horizontalCenter: parent?.horizontalCenter
        anchors.top: parent?.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Apps on session start")
        }

        StyledText {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small
            Layout.leftMargin: Tokens.padding.large
            visible: (ShellExtras.autostart ?? []).length === 0
            text: Tr.tr("No apps yet. Apps here open right after boot, behind the lock screen.")
            color: Colours.palette.m3onSurfaceVariant
            wrapMode: Text.WordWrap
            font: Tokens.font.body.small
        }

        Repeater {
            model: ScriptModel {
                values: [...(ShellExtras.autostart ?? [])]
            }

            ConnectedRect {
                id: itemRow

                required property var modelData
                required property int index
                readonly property var entry: root.entryFor(modelData)

                Layout.fillWidth: true
                first: index === 0
                last: false
                implicitHeight: itemLayout.implicitHeight + Tokens.padding.medium * 2

                RowLayout {
                    id: itemLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.largeIncreased
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    IconImage {
                        source: Quickshell.iconPath(itemRow.entry?.icon ?? "", "utilities-terminal")
                        implicitSize: Math.round(Tokens.font.icon.large.pointSize * 1.5)
                        opacity: itemRow.modelData.enabled === false ? 0.5 : 1
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: itemRow.entry?.name ?? itemRow.modelData.name ?? itemRow.modelData.id ?? "?"
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: itemRow.modelData.command ? itemRow.modelData.command : Tr.tr("App")
                            color: Colours.palette.m3outline
                            font: Tokens.font.label.small
                            elide: Text.ElideMiddle
                        }
                    }

                    StyledSwitch {
                        checked: itemRow.modelData.enabled !== false
                        onToggled: root.setEnabled(itemRow.index, checked)
                    }

                    IconButton {
                        icon: "close"
                        type: IconButton.Text
                        onClicked: root.remove(itemRow.index)
                    }
                }
            }
        }

        DialogSelectButton {
            Layout.fillWidth: true

            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Add app")
            header: Tr.tr("Choose an app")
            acceptLabel: Tr.tr("Add")

            model: [...DesktopEntries.applications.values].filter(a => a.id && a.name && !(ShellExtras.autostart ?? []).some(i => i.id === a.id)).sort((a, b) => a.name.localeCompare(b.name)).map(a => ({
                        id: a.id,
                        label: a.name
                    }))

            onAccepted: {
                if (selectedItem)
                    root.addApp(selectedItem);
            }
        }

        TextFieldRow {
            last: true
            label: Tr.tr("Add command")
            subtext: Tr.tr("Enter to add (e.g. a script or an app with arguments)")
            placeholderText: Tr.tr("command…")
            onEditingFinished: v => {
                if (v.trim().length > 0) {
                    root.addCommand(v);
                    clear();
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Lock screen and intro")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Boot screen on first lock")
            subtext: Tr.tr("Calm space screen when the PC turns on (other locks use the classic one)")
            checked: ShellExtras.firstBootLock
            onToggled: ShellExtras.firstBootLock = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Modern sounds")
            subtext: Tr.tr("New sounds on regular locks too")
            checked: ShellExtras.modernSounds
            onToggled: ShellExtras.modernSounds = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Intro on first boot")
            subtext: Tr.tr("Animation before the boot screen")
            enabled: ShellExtras.firstBootLock
            checked: ShellExtras.introEnabled
            onToggled: ShellExtras.introEnabled = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Boot sounds")
            enabled: ShellExtras.firstBootLock
            checked: ShellExtras.introSound
            onToggled: ShellExtras.introSound = checked
        }

        RowButton {
            last: true
            icon: "play_circle"
            text: Tr.tr("Watch the intro now")
            subtext: Tr.tr("Locks the screen and plays the intro (unlock with your password)")
            onClicked: Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "lock", "intro"])
        }
    }
}
