pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

StyledRect {
    id: root

    readonly property var apps: {
        const pinned = DockSettings.pinnedApps.map(id => DesktopEntries.heuristicLookup(id)).filter(e => e?.icon);
        const rest = DesktopEntries.applications.values.filter(e => e.icon && !e.noDisplay && !pinned.includes(e));
        return pinned.concat(rest).slice(0, 8);
    }

    implicitHeight: 76
    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainerHigh

    RowLayout {
        anchors.centerIn: parent
        spacing: Tokens.spacing.large

        Repeater {
            model: root.apps

            TintedIcon {
                required property var modelData

                implicitSize: 44
                source: IconThemes.icon(modelData.icon, "image-missing")
                tint: DockSettings.iconTint
                colour: DockSettings.tintColour
                saturation: DockSettings.iconSaturation
            }
        }
    }
}
