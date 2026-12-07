pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.modules.settings.common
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
