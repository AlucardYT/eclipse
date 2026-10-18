pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Inicialização: apps que abrem ao entrar na sessão, intro e tela de bloqueio.
// Tudo fica em ~/.config/caelestia/extras.json (ver services/ShellExtras.qml).
PageBase {
    id: root

    title: Tr.tr("Inicialização")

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
            text: Tr.tr("Apps ao iniciar a sessão")
        }

        StyledText {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small
            Layout.leftMargin: Tokens.padding.large
            visible: (ShellExtras.autostart ?? []).length === 0
            text: Tr.tr("Nenhum app ainda. Os apps daqui abrem sozinhos logo depois do boot (atrás da tela de bloqueio).")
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
                        implicitWidth: 28
                        implicitHeight: 28
                        opacity: itemRow.modelData.enabled === false ? 0.5 : 1
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: itemRow.entry?.name ?? itemRow.modelData.name ?? itemRow.modelData.id ?? "?"
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: itemRow.modelData.command ? itemRow.modelData.command : Tr.tr("App")
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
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
            label: Tr.tr("Adicionar app")
            header: Tr.tr("Escolha um app")
            acceptLabel: Tr.tr("Adicionar")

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
            label: Tr.tr("Adicionar comando")
            subtext: Tr.tr("Enter para adicionar (ex.: um script ou app com argumentos)")
            placeholderText: Tr.tr("comando…")
            onEditingFinished: v => {
                if (v.trim().length > 0) {
                    root.addCommand(v);
                    clear();
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Tela de bloqueio e intro")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Tela de boot no primeiro bloqueio")
            subtext: Tr.tr("Tela espacial calma ao ligar o PC (os outros bloqueios usam a clássica)")
            checked: ShellExtras.firstBootLock
            onToggled: ShellExtras.firstBootLock = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Sons modernos")
            subtext: Tr.tr("Sons novos também nos bloqueios normais")
            checked: ShellExtras.modernSounds
            onToggled: ShellExtras.modernSounds = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Intro no primeiro boot")
            subtext: Tr.tr("Animação antes da tela de boot")
            enabled: ShellExtras.firstBootLock
            checked: ShellExtras.introEnabled
            onToggled: ShellExtras.introEnabled = checked
        }

        ToggleRow {
            Layout.fillWidth: true
            text: Tr.tr("Sons do boot")
            enabled: ShellExtras.firstBootLock
            checked: ShellExtras.introSound
            onToggled: ShellExtras.introSound = checked
        }

        RowButton {
            last: true
            icon: "play_circle"
            text: Tr.tr("Ver a intro agora")
            subtext: Tr.tr("Bloqueia a tela e toca a intro (desbloqueie com a senha)")
            onClicked: Quickshell.execDetached(["qs", "-c", "caelestia", "ipc", "call", "lock", "intro"])
        }
    }
}
