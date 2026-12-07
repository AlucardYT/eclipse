import QtQuick
import QtQuick.Layouts
import qs.components.rows
import qs.components.controls
import qs.modules.nexus.common
import Eclipse.Config
import qs.i18n

PageBase {
    id: root

    readonly property list<MenuItem> positionItems: [
        MenuItem { text: Tr.tr("Top Left") },
        MenuItem { text: Tr.tr("Top Center") },
        MenuItem { text: Tr.tr("Top Right") },
        MenuItem { text: Tr.tr("Middle Left") },
        MenuItem { text: Tr.tr("Middle Center") },
        MenuItem { text: Tr.tr("Middle Right") },
        MenuItem { text: Tr.tr("Bottom Left") },
        MenuItem { text: Tr.tr("Bottom Center") },
        MenuItem { text: Tr.tr("Bottom Right") }
    ]

    title: Tr.tr("Picture in Picture")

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
            text: Tr.tr("Behaviour")
        }

        SelectRow {
            first: true
            label: Tr.tr("Position")
            subtext: Tr.tr("Anchor quadrant for Picture in Picture windows")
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
            text: Tr.tr("Follow active focus")
            subtext: Tr.tr("Automatically warp PiP to the active monitor and workspace")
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
