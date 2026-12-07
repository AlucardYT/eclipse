pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.effects
import qs.services

GridLayout {
    id: root

    readonly property var names: {
        const pinned = DockSettings.pinnedApps.map(id => DesktopEntries.heuristicLookup(id)?.icon).filter(i => !!i);
        const rest = DesktopEntries.applications.values.filter(e => e.icon && !e.noDisplay).map(e => e.icon);
        return [...new Set(pinned.concat(rest))].slice(0, 4);
    }

    Layout.fillWidth: true
    Layout.margins: Tokens.padding.medium
    columns: 2
    columnSpacing: Tokens.spacing.small
    rowSpacing: Tokens.spacing.small

    Component.onCompleted: IconThemes.preview(names)
    onNamesChanged: IconThemes.preview(names)

    Connections {
        target: IconThemes

        function onThemesChanged(): void {
            IconThemes.preview(root.names);
        }

        function onUseLightChanged(): void {
            IconThemes.preview(root.names);
        }
    }

    Repeater {
        model: IconThemes.themes

        StyledRect {
            id: pack

            required property var modelData
            readonly property bool chosen: IconThemes.active === modelData.id

            Layout.fillWidth: true
            implicitHeight: packColumn.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.large
            color: chosen ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHighest
            border.width: chosen ? 2 : 0
            border.color: Colours.palette.m3primary

            StateLayer {
                radius: pack.radius
                onClicked: IconThemes.select(pack.modelData.id)
            }

            ColumnLayout {
                id: packColumn

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.small

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: root.names

                        TintedIcon {
                            required property string modelData

                            implicitSize: 32
                            source: IconThemes.previewIcon(pack.modelData.id, modelData)
                            tint: DockSettings.iconTint
                            colour: DockSettings.tintColour
                            saturation: DockSettings.iconSaturation
                        }
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    text: pack.modelData.id.replace(/[-_]/g, " ")
                    horizontalAlignment: Text.AlignHCenter
                    color: pack.chosen ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                    elide: Text.ElideRight
                }
            }
        }
    }
}
