pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services
import qs.modules.settings.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Launcher")
    isSubPage: true

    function moveTab(id: string, dir: int): void {
        const ids = Apps.orderedTabDefs.map(d => d.id);
        const i = ids.indexOf(id);
        const j = i + dir;
        if (i < 0 || j < 0 || j >= ids.length)
            return;
        [ids[i], ids[j]] = [ids[j], ids[i]];
        ShellExtras.launcherTabOrder = ids;
    }

    function toggleTabHidden(id: string): void {
        const hidden = [...(ShellExtras.launcherTabsHidden ?? [])];
        const i = hidden.indexOf(id);
        if (i >= 0)
            hidden.splice(i, 1);
        else
            hidden.push(id);
        ShellExtras.launcherTabsHidden = hidden;
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        TextFieldRow {
            last: true
            label: Tr.tr("Action prefix")
            subtext: Tr.tr("Prefix used to run actions in the launcher")
            configNode: root.targetConfig.launcher
            propertyName: "actionPrefix"
            errorText: Tr.tr("Prefix must not be alphanumeric")
            value: root.targetConfig.launcher.actionPrefix === ">" ? "" : root.targetConfig.launcher.actionPrefix
            placeholderText: ">"
            maximumLength: 1
            smallField: true
            validate: /^[^a-zA-Z0-9\s]$/
            onEditingFinished: value => {
                if (!field.valid)
                    return;
                root.targetConfig.launcher.actionPrefix = value || ">";
                if (root.targetConfig.launcher.actionPrefix === ">")
                    clear();
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Category tabs")
        }

        ToggleRow {
            last: !ShellExtras.launcherTabs
            text: Tr.tr("Show tab names")
            subtext: Tr.tr("When off, only icons are shown")
            enabled: ShellExtras.launcherTabs
            opacity: enabled ? 1 : 0.5
            checked: ShellExtras.launcherTabNames
            onToggled: ShellExtras.launcherTabNames = checked
        }

        Repeater {
            model: ShellExtras.launcherTabs ? Apps.orderedTabDefs : []

            ConnectedRect {
                id: tabRow

                required property var modelData
                required property int index

                readonly property bool tabHidden: (ShellExtras.launcherTabsHidden ?? []).includes(modelData.id)

                Layout.fillWidth: true
                last: index === Apps.orderedTabDefs.length - 1
                implicitHeight: tabRowLayout.implicitHeight + Tokens.padding.small * 2

                RowLayout {
                    id: tabRowLayout

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.padding.large
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: tabRow.modelData.icon
                        color: tabRow.tabHidden ? Colours.palette.m3outline : Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: tabRow.modelData.text
                        color: tabRow.tabHidden ? Colours.palette.m3outline : Colours.palette.m3onSurface
                        font: Tokens.font.body.medium
                        elide: Text.ElideRight
                    }

                    IconButton {
                        icon: "arrow_upward"
                        type: IconButton.Text
                        disabled: tabRow.index === 0
                        onClicked: root.moveTab(tabRow.modelData.id, -1)
                    }

                    IconButton {
                        icon: "arrow_downward"
                        type: IconButton.Text
                        disabled: tabRow.index === Apps.orderedTabDefs.length - 1
                        onClicked: root.moveTab(tabRow.modelData.id, 1)
                    }

                    IconButton {
                        icon: tabRow.tabHidden ? "visibility_off" : "visibility"
                        type: IconButton.Text
                        onClicked: root.toggleTabHidden(tabRow.modelData.id)
                    }
                }
            }
        }
    }
}
