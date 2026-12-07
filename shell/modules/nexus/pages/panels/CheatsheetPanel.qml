pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.modules.nexus.common
import qs.modules.cheatsheet
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Keybind cheatsheet")
    isSubPage: true

    function setHidden(name: string, hidden: bool): void {
        const list = (ShellExtras.cheatsheetHidden ?? []).filter(n => n !== name);
        if (hidden)
            list.push(name);
        ShellExtras.cheatsheetHidden = list;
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

        ToggleRow {
            first: true
            text: Tr.tr("Fit to screen")
            subtext: Tr.tr("Shrinks the cheatsheet so everything shows without scrolling")
            checked: ShellExtras.cheatsheetFit
            onToggled: ShellExtras.cheatsheetFit = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Commands tab")
            subtext: Tr.tr("Show the tab with terminal commands")
            checked: ShellExtras.cheatsheetCommands
            onToggled: ShellExtras.cheatsheetCommands = checked
        }

        SectionHeader {
            text: Tr.tr("Keybind categories")
        }

        Repeater {
            model: Cheatsheet.categories

            ToggleRow {
                required property var modelData
                required property int index

                first: index === 0
                last: index === Cheatsheet.categories.length - 1
                text: modelData.name
                subtext: Tr.tr("%1 keybinds").arg(modelData.binds.length)
                checked: !(ShellExtras.cheatsheetHidden ?? []).includes(modelData.name)
                onToggled: root.setHidden(modelData.name, !checked)
            }
        }
    }
}
