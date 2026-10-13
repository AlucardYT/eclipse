import QtQuick
import QtQuick.Layouts
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import Caelestia.Config

PageBase {
    id: root

    title: qsTr("Quick Share")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Inicialização")
        }

        ToggleRow {
            first: true
            last: true
            text: qsTr("Iniciar junto com o shell")
            subtext: qsTr("Ativar o Quick Share quando o shell iniciar")
            configNode: root.targetConfig.services
            propertyName: "quickShareAutoStart"
            checked: root.targetConfig.services.quickShareAutoStart
            onToggled: {
                root.targetConfig.services.quickShareAutoStart = checked;
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: qsTr("Status")
        }

        ToggleRow {
            first: true
            last: true
            text: qsTr("Ativar Quick Share")
            subtext: QuickShare.isEnabled ? qsTr("Visível para dispositivos próximos") : qsTr("Desativado")
            checked: QuickShare.isEnabled
            onToggled: {
                QuickShare.setEnabled(checked);
                QuickShare.setVisible(checked);
            }
        }
    }
}
