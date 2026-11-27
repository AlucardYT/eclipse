pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n

ColumnLayout {
    id: root

    required property PopoutState popouts
    property var model: popouts.dockModel

    property bool isPinned: {
        if (!model)
            return false;
        const current = GlobalConfig.launcher.favouriteApps || [];
        for (let i = 0; i < current.length; i++) {
            if (model.id === current[i] || (model.entry && model.entry.id === current[i])) {
                return true;
            }
        }
        return false;
    }

    implicitWidth: Tokens.sizes.bar.batteryWidth
    spacing: Tokens.spacing.medium

    Surface {
        Layout.fillWidth: true
        implicitHeight: cardLayout.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        clip: true
        visible: model && model.entry != null

        ColumnLayout {
            id: cardLayout

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.small

            ActionItem {
                icon: root.isPinned ? "keep_off" : "keep"
                text: root.isPinned ? Tr.tr("Desafixar do dock") : Tr.tr("Fixar no dock")

                onClicked: {
                    if (root.isPinned) {
                        const current = GlobalConfig.launcher.favouriteApps ? [...GlobalConfig.launcher.favouriteApps] : [];
                        let index = current.indexOf(root.model.id);
                        if (index === -1 && root.model.entry)
                            index = current.indexOf(root.model.entry.id);
                        if (index !== -1) {
                            current.splice(index, 1);
                            GlobalConfig.launcher.favouriteApps = current;
                        }
                    } else {
                        const current = GlobalConfig.launcher.favouriteApps ? [...GlobalConfig.launcher.favouriteApps] : [];
                        const idToPin = root.model.entry ? root.model.entry.id : root.model.id;
                        if (!current.includes(idToPin)) {
                            current.push(idToPin);
                            GlobalConfig.launcher.favouriteApps = current;
                        }
                    }
                    root.popouts.hasCurrent = false;
                }
            }

            ActionItem {
                icon: "open_in_new"
                text: Tr.tr("Abrir nova janela")

                onClicked: {
                    if (root.model.entry) {
                        const subCmd = root.model.entry.runInTerminal
                            ? [...GlobalConfig.general.apps.terminal, `${Quickshell.shellDir}/assets/wrap_term_launch.sh`, ...model.entry.command]
                            : root.model.entry.command;
                        Quickshell.execDetached({
                            command: subCmd,
                            workingDirectory: root.model.entry.workingDirectory
                        });
                    }
                    root.popouts.hasCurrent = false;
                }
            }
        }
    }

    IconTextButton {
        Layout.fillWidth: true
        inactiveColour: Colours.palette.m3errorContainer
        inactiveOnColour: Colours.palette.m3onErrorContainer
        verticalPadding: Tokens.padding.small
        text: Tr.tr("Finalizar tarefa")
        icon: "close"
        visible: model && model.toplevels && model.toplevels.length > 0

        onClicked: {
            for (const toplevel of model.toplevels) {
                Hypr.dispatch(Hypr.usingLua ? `hl.dsp.window.close({ window = "address:0x${toplevel.address}" })` : `closewindow address:0x${toplevel.address}`);
            }
            root.popouts.hasCurrent = false;
        }
    }

    component ActionItem: Item {
        id: action

        required property string icon
        required property string text

        signal clicked

        Layout.fillWidth: true
        implicitHeight: actionRow.implicitHeight

        StateLayer {
            anchors.margins: -Tokens.padding.small
            anchors.leftMargin: -Tokens.padding.medium
            anchors.rightMargin: -Tokens.padding.medium
            radius: Tokens.rounding.full

            onClicked: action.clicked()
        }

        RowLayout {
            id: actionRow

            anchors.left: parent.left
            anchors.right: parent.right
            spacing: Tokens.spacing.medium

            MaterialIcon {
                text: action.icon
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledText {
                Layout.fillWidth: true
                text: action.text
                elide: Text.ElideRight
            }
        }
    }
}
