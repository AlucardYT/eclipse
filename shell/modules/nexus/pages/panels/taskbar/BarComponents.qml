pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    readonly property var builtinComponents: ({
            logo: Tr.tr("Logo"),
            workspaces: Tr.tr("Áreas de trabalho"),
            github: Tr.tr("GitHub"),
            spotify: Tr.tr("Spotify"),
            spacer: Tr.tr("Espaçador"),
            activeWindow: Tr.tr("Janela ativa"),
            tray: Tr.tr("Bandeja do sistema"),
            clock: Tr.tr("Relógio"),
            statusIcons: Tr.tr("Ícones de status"),
            dock: Tr.tr("Dock"),
            power: Tr.tr("Menu de energia")
        })

    readonly property bool isHorizontal: root.targetConfig.bar.position === "top" || root.targetConfig.bar.position === "bottom"
    readonly property string startLabel: isHorizontal ? Tr.tr("Esquerda") : Tr.tr("Em cima")
    readonly property string endLabel: isHorizontal ? Tr.tr("Direita") : Tr.tr("Embaixo")

    title: Tr.tr("Componentes da barra de tarefas")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        EntrySectionEditor {
            sectionLabel: root.startLabel
            targetList: root.targetConfig.bar.entries.start
            first: true
        }

        EntrySectionEditor {
            sectionLabel: Tr.tr("Centro")
            targetList: root.targetConfig.bar.entries.center
        }

        EntrySectionEditor {
            sectionLabel: root.endLabel
            targetList: root.targetConfig.bar.entries.end
        }
    }

    component EntrySectionEditor: ColumnLayout {
        id: sectionEditor

        required property string sectionLabel
        required property var targetList
        property bool first

        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: sectionEditor.first
            text: sectionEditor.sectionLabel
        }

        ListEditor {
            function labelFor(item: var): string {
                const prettyName = root.builtinComponents[item.id];
                if (prettyName)
                    return prettyName;
                const label = item.id.replace(/([A-Z])/g, " $1");
                return label.charAt(0).toUpperCase() + label.slice(1).toLowerCase();
            }

            function toggledFor(item: var): bool {
                return item.enabled;
            }

            z: 1
            first: true
            values: sectionEditor.targetList.values
            onItemMoved: (from, to) => {
                sectionEditor.targetList.move(from, to);
                root.targetConfig.save();
            }
            onItemRemoved: index => {
                sectionEditor.targetList.remove(index);
                root.targetConfig.save();
            }
            onItemToggled: (index, checked) => {
                sectionEditor.targetList.at(index).enabled = checked;
                root.targetConfig.save();
            }
        }

        DialogSelectButton {
            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Adicionar item")
            header: Tr.tr("Adicionar novo item")
            acceptLabel: Tr.tr("Adicionar")

            model: {
                const builtins = Object.keys(root.builtinComponents).map(k => ({
                            id: k,
                            label: root.builtinComponents[k]
                        }));
                return builtins;
            }

            onAccepted: {
                if (!selectedItem) // Should never happen but just in case
                    return;

                sectionEditor.targetList.insert({
                    id: selectedItem,
                    enabled: true
                });
                root.targetConfig.save();
            }
        }
    }
}
