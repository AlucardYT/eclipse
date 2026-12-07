pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n

RowLayout {
    id: root

    spacing: Tokens.spacing.medium

    Variants {
        id: screenVariants

        model: ["", ...Screens.screens.map(s => s.name)]

        MenuItem {
            required property string modelData

            text: modelData === "" ? Tr.tr("Global") : modelData
            icon: modelData === "" ? "globe" : "desktop_windows"
            onClicked: SettingsUi.targetScreen = modelData
        }
    }

    StyledText {
        text: SettingsUi.targetScreen === "" ? Tr.tr("Applies to all monitors") : Tr.tr("Per-monitor overrides")
        font: Tokens.font.label.medium
        color: Colours.palette.m3onSurfaceVariant
    }

    SplitButton {
        type: SplitButton.Tonal
        fallbackIcon: SettingsUi.targetScreen === "" ? "globe" : "desktop_windows"
        fallbackText: SettingsUi.targetScreen === "" ? Tr.tr("Global") : SettingsUi.targetScreen
        menuItems: screenVariants.instances
        active: screenVariants.instances.find(i => (SettingsUi.targetScreen === "" && i.modelData === "") || i.modelData === SettingsUi.targetScreen) ?? screenVariants.instances[0]
    }
}
