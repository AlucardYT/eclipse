import QtQuick
import QtQuick.Layouts
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import Caelestia.Config
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Quick Share")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("Inicialização")
        }

        ToggleRow {
            first: true
            last: true
            text: Tr.tr("Iniciar junto com o shell")
            subtext: Tr.tr("Ativar o Quick Share quando o shell iniciar")
            configNode: root.targetConfig.services
            propertyName: "quickShareAutoStart"
            checked: root.targetConfig.services.quickShareAutoStart
            onToggled: {
                root.targetConfig.services.quickShareAutoStart = checked;
                root.targetConfig.save();
            }
        }

        SectionHeader {
            text: Tr.tr("Status")
        }

        ToggleRow {
            first: true
            last: true
            text: Tr.tr("Ativar Quick Share")
            subtext: QuickShare.isEnabled ? Tr.tr("Visível para dispositivos próximos") : Tr.tr("Desativado")
            checked: QuickShare.isEnabled
            onToggled: {
                QuickShare.setEnabled(checked);
                QuickShare.setVisible(checked);
            }
        }
    }
}
