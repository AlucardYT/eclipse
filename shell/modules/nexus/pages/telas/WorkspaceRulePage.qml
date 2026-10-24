pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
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

    title: rule ? Tr.tr("Workspace %1").arg(rule.workspace) : Tr.tr("Regra de workspace")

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

                text: modelData === "" ? Tr.tr("Qualquer tela") : modelData
                value: modelData
            }
        }

        StepperRow {
            first: true
            enabled: !!root.rule
            label: Tr.tr("Número do workspace")
            value: root.rule ? parseInt(root.rule.workspace) : 1
            from: 1
            to: 99
            onMoved: v => {
                if (!Telas.rules.some((r, i) => i !== root.idx && parseInt(r.workspace) === v))
                    Telas.setRule(root.idx, { workspace: v });
            }
        }

        SelectRow {
            label: Tr.tr("Tela")
            subtext: Tr.tr("O workspace sempre abre nesta tela")
            menuItems: monItems.instances
            active: menuItems.find(i => i.value === (root.rule?.monitor ?? "")) ?? null
            onSelected: item => Telas.setRule(root.idx, { monitor: item.value })
        }

        ToggleRow {
            text: Tr.tr("Padrão da tela")
            subtext: Tr.tr("É o workspace que aparece quando a tela liga")
            checked: root.rule?.isDefault ?? false
            disabled: !root.rule?.monitor
            onToggled: Telas.setRule(root.idx, { isDefault: checked })
        }

        ToggleRow {
            text: Tr.tr("Sempre existe")
            subtext: Tr.tr("Não some quando fica vazio")
            checked: root.rule?.persistent ?? false
            onToggled: Telas.setRule(root.idx, { persistent: checked })
        }

        TextFieldRow {
            last: true
            label: Tr.tr("Nome")
            subtext: Tr.tr("Aparece no lugar do número (vazio = número)")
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
            text: Tr.tr("Remover regra")
            onClicked: {
                const i = root.idx;
                Telas.editingRule = -1;
                root.nState.closeSubPage();
                Telas.removeRule(i);
            }
        }
    }
}
