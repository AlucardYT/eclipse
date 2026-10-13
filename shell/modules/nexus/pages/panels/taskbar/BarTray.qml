pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.modules.nexus.common

PageBase {
    id: root

    title: Tr.tr("Bandeja")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        ToggleRow {
            first: true
            text: qsTr("Plano de fundo")
            configNode: root.targetConfig.bar.tray
            propertyName: "background"
            checked: root.targetConfig.bar.tray.background
            onToggled: {
                root.targetConfig.bar.tray.background = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Recolorir ícones")
            configNode: root.targetConfig.bar.tray
            propertyName: "recolour"
            checked: root.targetConfig.bar.tray.recolour
            onToggled: {
                root.targetConfig.bar.tray.recolour = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: qsTr("Compacto")
            configNode: root.targetConfig.bar.tray
            propertyName: "compact"
            checked: root.targetConfig.bar.tray.compact
            onToggled: {
                root.targetConfig.bar.tray.compact = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: qsTr("Abrir pop-up ao passar o mouse")
            subtext: qsTr("Mostrar o menu da bandeja ao passar o mouse")
            configNode: root.targetConfig.bar.popouts
            propertyName: "tray"
            checked: root.targetConfig.bar.popouts.tray
            onToggled: {
                root.targetConfig.bar.popouts.tray = checked;
                root.targetConfig.save();
            }
        }
    }
}
