import QtQuick
import QtQuick.Layouts
import qs.components.rows
import qs.modules.settings.common
import qs.services
import Eclipse.Config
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
            text: Tr.tr("Status")
        }

        ToggleRow {
            first: true
            last: true
            text: Tr.tr("Enable Quick Share")
            subtext: QuickShare.isEnabled ? Tr.tr("Discoverable by nearby devices") : Tr.tr("Disabled")
            checked: QuickShare.isEnabled
            onToggled: {
                QuickShare.setEnabled(checked);
                QuickShare.setVisible(checked);
            }
        }
    }
}
