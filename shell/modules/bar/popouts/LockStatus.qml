import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.components
import qs.services
import qs.i18n

ColumnLayout {
    required property PopoutState popouts

    property bool _isSidebarOpen: popouts.sidebarOpen && popouts.isHorizontal && popouts.currentSection === "end"

    implicitWidth: Math.max(Tokens.sizes.bar.networkWidth, _isSidebarOpen ? Tokens.sizes.sidebar.width - Tokens.padding.extraLargeIncreased : 0)
    spacing: Tokens.spacing.medium

    PopoutHeader {
        text: Tr.tr("Travas do teclado")
    }

    Surface {
        Layout.fillWidth: true
        implicitWidth: cardLayout.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: cardLayout.implicitHeight + Tokens.padding.medium * 2
        radius: Tokens.rounding.medium
        clip: true

        ColumnLayout {
            id: cardLayout

            width: parent.width - Tokens.padding.medium * 2
            x: Tokens.padding.medium
            y: Tokens.padding.medium
            spacing: Tokens.spacing.small

            LockRow {
                icon: "keyboard_capslock_badge"
                label: Tr.tr("Caps Lock")
                locked: Hypr.capsLock
            }

            LockRow {
                icon: "looks_one"
                label: Tr.tr("Num Lock")
                locked: Hypr.numLock
            }
        }
    }

    component LockRow: RowLayout {
        id: row

        required property string icon
        required property string label
        required property bool locked

        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        MaterialIcon {
            text: row.icon
            color: row.locked ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            fill: row.locked ? 1 : 0
        }

        StyledText {
            Layout.fillWidth: true
            text: row.label
            elide: Text.ElideRight
        }

        StyledText {
            text: row.locked ? Tr.tr("ligado") : Tr.tr("desligado")
            color: row.locked ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }
    }
}
