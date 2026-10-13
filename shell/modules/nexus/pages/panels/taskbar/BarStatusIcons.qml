pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services
import qs.modules.nexus.common

PageBase {
    id: root

    readonly property var builtinIcons: ({
            lockStatus: qsTr("Teclas de trava"),
            kbLayout: qsTr("Layout do teclado"),
            audio: qsTr("Alto-falantes"),
            microphone: qsTr("Microfone"),
            network: qsTr("Rede"),
            bluetooth: qsTr("Bluetooth"),
            battery: qsTr("Bateria"),
            peripheralBattery: qsTr("Bateria de periféricos"),
            notifications: qsTr("Notificações")
        })

    title: Tr.tr("Ícones de status")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Visible icons
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small

            StyledText {
                text: qsTr("Ícones visíveis")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
                elide: Text.ElideRight
            }

            PerMonitorStatusChip {
                configNode: root.targetConfig.bar
                propertyName: "statusIcons"
            }

            Item {
                Layout.fillWidth: true
            }
        }

        ListEditor {
            function labelFor(item: var): string {
                const prettyName = root.builtinIcons[item.id];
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
            values: root.targetConfig.bar.statusIcons.values
            onItemMoved: (from, to) => {
                root.targetConfig.bar.statusIcons.move(from, to);
                root.targetConfig.save();
            }
            onItemRemoved: index => {
                root.targetConfig.bar.statusIcons.remove(index);
                root.targetConfig.save();
            }
            onItemToggled: (index, checked) => {
                root.targetConfig.bar.statusIcons.at(index).enabled = checked;
                root.targetConfig.save();
            }
        }

        DialogSelectButton {
            id: addItemContainer

            rootParent: root.flickable
            icon: "add"
            label: Tr.tr("Adicionar item")
            header: Tr.tr("Adicionar novo item")
            acceptLabel: Tr.trCtx("Adicionar", "button")

            model: {
                const builtins = Object.keys(root.builtinIcons).map(k => ({
                            id: k,
                            label: root.builtinIcons[k]
                        }));
                return builtins;
            }

            onAccepted: {
                if (!selectedItem) // Should never happen but just in case
                    return;

                root.targetConfig.bar.statusIcons.insert({
                    id: selectedItem,
                    enabled: true
                });
                root.targetConfig.save();
            }
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Comportamento")
        }

        ToggleRow {
            first: true
            last: true
            text: qsTr("Abrir pop-up ao passar o mouse")
            subtext: qsTr("Mostrar detalhes ao passar o mouse nos ícones de status")
            configNode: root.targetConfig.bar.popouts
            propertyName: "statusIcons"
            checked: root.targetConfig.bar.popouts.statusIcons
            onToggled: {
                root.targetConfig.bar.popouts.statusIcons = checked;
                root.targetConfig.save();
            }
        }
    }
}
