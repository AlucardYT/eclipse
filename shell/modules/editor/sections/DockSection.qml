pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.modules.nexus.common
import qs.i18n

StyledFlickable {
    id: root

    required property Item panel

    function move(i: int, d: int): void {
        const l = [...DockSettings.pinnedApps];
        const j = i + d;
        if (j < 0 || j >= l.length)
            return;
        [l[i], l[j]] = [l[j], l[i]];
        DockSettings.pinnedApps = l;
    }

    contentHeight: column.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick

    SmoothWheel {
        goal: root
    }

    ColumnLayout {
        id: column

        width: root.width
        spacing: Tokens.spacing.extraSmall / 2

        ToggleRow {
            Layout.topMargin: Tokens.spacing.small
            first: true
            text: Tr.tr("Show dock")
            subtext: Tr.tr("App bar at the bottom of the screen")
            checked: DockSettings.enabled
            onToggled: DockSettings.enabled = checked
        }

        ToggleRow {
            enabled: DockSettings.enabled
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("When off, drag up from the bottom edge")
            checked: DockSettings.showOnHover
            onToggled: DockSettings.showOnHover = checked
        }

        StepperRow {
            last: true
            enabled: DockSettings.enabled
            label: Tr.tr("Apps at full size")
            subtext: Tr.tr("Icons shrink past this many apps")
            value: DockSettings.maxSlots
            from: 3
            to: 16
            onMoved: v => DockSettings.maxSlots = Math.round(v)
        }

        SectionHeader {
            text: Tr.tr("Pinned apps")
        }

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: pinnedApps.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surfaceContainerHigh
            opacity: DockSettings.enabled ? 1 : 0.5

            Flow {
                id: pinnedApps

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.small

                Repeater {
                    model: DockSettings.pinnedApps

                    Item {
                        id: app

                        required property string modelData
                        required property int index
                        readonly property var entry: DesktopEntries.heuristicLookup(modelData)

                        width: 64
                        height: 78

                        HoverHandler {
                            id: appHover
                        }

                        StyledRect {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 52
                            height: 52
                            radius: Tokens.rounding.large
                            color: appHover.hovered ? Colours.palette.m3surfaceContainerHighest : "transparent"

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 40
                                source: Quickshell.iconPath(app.entry?.icon ?? app.modelData, "application-x-executable")
                            }
                        }

                        StyledText {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            text: app.entry?.name ?? app.modelData
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                        }

                        Row {
                            anchors.top: parent.top
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.topMargin: -6
                            visible: appHover.hovered
                            spacing: 0

                            SmallButton {
                                icon: "chevron_left"
                                visible: app.index > 0
                                onActivated: root.move(app.index, -1)
                            }

                            SmallButton {
                                icon: "close"
                                danger: true
                                onActivated: DockSettings.pinnedApps = DockSettings.pinnedApps.filter(a => a !== app.modelData)
                            }

                            SmallButton {
                                icon: "chevron_right"
                                visible: app.index < DockSettings.pinnedApps.length - 1
                                onActivated: root.move(app.index, 1)
                            }
                        }
                    }
                }
            }
        }

        NavRow {
            Layout.topMargin: Tokens.spacing.small
            first: true
            last: true
            icon: "add"
            text: Tr.tr("Pinned apps and more")
            onClicked: root.panel.openNexus(6, 15)
        }
    }

    component SmallButton: StyledRect {
        id: b

        property string icon
        property bool danger

        signal activated

        implicitWidth: 22
        implicitHeight: 22
        radius: 11
        color: danger ? Colours.palette.m3errorContainer : Colours.palette.m3secondaryContainer

        StateLayer {
            onClicked: b.activated()
        }

        MaterialIcon {
            anchors.centerIn: parent
            text: b.icon
            color: b.danger ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSecondaryContainer
            font.pointSize: 10
        }
    }
}
