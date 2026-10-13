import QtQuick
import QtQuick.Layouts
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import Caelestia.Config

PageBase {
    id: root

    title: qsTr("Picture in Picture")

    readonly property list<MenuItem> positionItems: [
        MenuItem { text: qsTr("Em cima à esquerda") },
        MenuItem { text: qsTr("Em cima no centro") },
        MenuItem { text: qsTr("Em cima à direita") },
        MenuItem { text: qsTr("Meio à esquerda") },
        MenuItem { text: qsTr("Meio no centro") },
        MenuItem { text: qsTr("Meio à direita") },
        MenuItem { text: qsTr("Embaixo à esquerda") },
        MenuItem { text: qsTr("Embaixo no centro") },
        MenuItem { text: qsTr("Embaixo à direita") }
    ]

    function getPositionIndex(): int {
        const p = GlobalConfig.services.pipPosition.toLowerCase();
        if (p.includes("top")) {
            if (p.includes("left")) return 0;
            if (p.includes("center")) return 1;
            return 2;
        } else if (p.includes("middle")) {
            if (p.includes("left")) return 3;
            if (p.includes("center")) return 4;
            return 5;
        } else {
            if (p.includes("left")) return 6;
            if (p.includes("center")) return 7;
            return 8;
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Comportamento")
        }

        SelectRow {
            first: true
            label: qsTr("Posição")
            subtext: qsTr("Canto de ancoragem das janelas Picture in Picture")
            configNode: root.targetConfig.services
            propertyName: "pipPosition"
            menuItems: root.positionItems
            active: root.positionItems[root.getPositionIndex()]
            onSelected: item => {
                root.targetConfig.services.pipPosition = item.text.toLowerCase();
                root.targetConfig.save();
            }
        }

        ToggleRow {
            Layout.fillWidth: true
            last: true
            text: qsTr("Seguir o foco ativo")
            subtext: qsTr("Mover o PiP automaticamente para o monitor e área de trabalho ativos")
            configNode: root.targetConfig.services
            propertyName: "pipFollowFocus"
            checked: root.targetConfig.services.pipFollowFocus
            onToggled: {
                root.targetConfig.services.pipFollowFocus = checked;
                root.targetConfig.save();
            }
        }
    }
}
