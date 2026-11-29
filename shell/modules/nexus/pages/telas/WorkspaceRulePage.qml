pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Edita uma regra de workspace (Telas.editingRule); cada mudança salva e recarrega o Hyprland
PageBase {
    id: root

    readonly property int idx: Telas.editingRule
    readonly property var rule: Telas.rules[idx] ?? null

    title: rule ? Tr.tr("Workspace %1").arg(rule.workspace) : Tr.tr("Workspace rule")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Variants {
            id: monItems

            model: ["", ...Telas.realMonitors.map(m => m.name)]

            MenuItem {
                required property string modelData

                text: modelData === "" ? Tr.tr("Any display") : modelData
                value: modelData
            }
        }

        StepperRow {
            first: true
            enabled: !!root.rule
            label: Tr.tr("Workspace number")
            value: root.rule ? parseInt(root.rule.workspace) : 1
            from: 1
            to: 99
            onMoved: v => {
                if (!Telas.rules.some((r, i) => i !== root.idx && parseInt(r.workspace) === v))
                    Telas.setRule(root.idx, { workspace: v });
            }
        }

        SelectRow {
            label: Tr.tr("Display")
            subtext: Tr.tr("The workspace always opens on this display")
            menuItems: monItems.instances
            active: menuItems.find(i => i.value === (root.rule?.monitor ?? "")) ?? null
            onSelected: item => Telas.setRule(root.idx, { monitor: item.value })
        }

        ToggleRow {
            text: Tr.tr("Display default")
            subtext: Tr.tr("The workspace shown when the display turns on")
            checked: root.rule?.isDefault ?? false
            disabled: !root.rule?.monitor
            onToggled: Telas.setRule(root.idx, { isDefault: checked })
        }

        ToggleRow {
            text: Tr.tr("Always exists")
            subtext: Tr.tr("Doesn't disappear when empty")
            checked: root.rule?.persistent ?? false
            onToggled: Telas.setRule(root.idx, { persistent: checked })
        }

        TextFieldRow {
            last: true
            label: Tr.tr("Name")
            subtext: Tr.tr("Shown instead of the number (empty = number)")
            value: root.rule?.name ?? ""
            placeholderText: root.rule ? String(root.rule.workspace) : ""
            onEditingFinished: v => {
                if (root.rule && v.trim() !== root.rule.name)
                    Telas.setRule(root.idx, { name: v.trim() });
            }
        }

        RowButton {
            Layout.topMargin: Tokens.spacing.largeIncreased
            first: true
            last: true
            icon: "delete"
            text: Tr.tr("Remove rule")
            onClicked: {
                const i = root.idx;
                Telas.editingRule = -1;
                root.nState.closeSubPage();
                Telas.removeRule(i);
            }
        }
    }
}
