pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Paralaxe do wallpaper (modules/background/Background.qml). Opções em ShellExtras (extras.json).
PageBase {
    id: root

    title: Tr.tr("Parallax")
    isSubPage: true

    // Chips de opção (mesmo visual do WallpaperBeatPage)
    component ChipRow: ConnectedRect {
        id: chipRow

        required property list<string> values
        required property list<string> labels
        required property string current
        property string label
        signal picked(value: string)

        Layout.fillWidth: true
        implicitHeight: chipColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: chipColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: chipRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: chipRow.labels

                    delegate: StyledRect {
                        id: chip

                        required property string modelData
                        required property int index
                        readonly property bool selected: chipRow.values[index] === chipRow.current

                        implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: chip.radius
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: chipRow.picked(chipRow.values[chip.index])
                        }

                        StyledText {
                            id: chipText

                            anchors.centerIn: parent
                            text: chip.modelData
                            font: Tokens.font.body.small
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Wallpaper parallax")
            subtext: Tr.tr("The wallpaper is zoomed in and slides when you switch workspaces. Wallpaper Engine scenes only move with the native engine")
            checked: ShellExtras.parallax
            onToggled: ShellExtras.parallax = checked
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            label: Tr.tr("Zoom (more zoom = more movement)")
            // 0..1 no slider = 102%..200%
            value: (ShellExtras.parallaxZoom - 1.02) / 0.98
            valueLabel: Math.round(ShellExtras.parallaxZoom * 100) + "%"
            onMoved: v => ShellExtras.parallaxZoom = Math.round((1.02 + v * 0.98) * 100) / 100
        }

        ChipRow {
            enabled: ShellExtras.parallax
            label: Tr.tr("Direction")
            values: ["horizontal", "vertical"]
            labels: [Tr.tr("↔ Horizontal"), Tr.tr("↕ Vertical")]
            current: ShellExtras.parallaxDirection === "vertical" ? "vertical" : "horizontal"
            onPicked: v => ShellExtras.parallaxDirection = v
        }

        ToggleRow {
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            text: Tr.tr("Inverted")
            subtext: ShellExtras.parallaxDirection === "vertical"
                ? (ShellExtras.parallaxInvert ? Tr.tr("Next workspace: the view goes up") : Tr.tr("Next workspace: the view goes down"))
                : (ShellExtras.parallaxInvert ? Tr.tr("Next workspace: the view goes left") : Tr.tr("Next workspace: the view goes right"))
            checked: ShellExtras.parallaxInvert
            onToggled: ShellExtras.parallaxInvert = checked
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            label: Tr.tr("Workspaces to reach the wallpaper's end")
            // 0 = automático (todos), depois 2..20
            value: ShellExtras.parallaxWorkspaces / Parallax.maxWorkspaces
            valueLabel: ShellExtras.parallaxWorkspaces > 0 ? String(ShellExtras.parallaxWorkspaces) : Tr.tr("Automatic (%1)").arg(Parallax.maxWorkspaces)
            onMoved: v => {
                const n = Math.round(v * Parallax.maxWorkspaces);
                ShellExtras.parallaxWorkspaces = n < 2 ? 0 : n;
            }
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            label: Tr.tr("Movement duration")
            // 0..1 = 150..1500 ms
            value: (ShellExtras.parallaxDuration - 150) / 1350
            valueLabel: ShellExtras.parallaxDuration + " ms"
            onMoved: v => ShellExtras.parallaxDuration = Math.round((150 + v * 1350) / 50) * 50
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            text: Tr.tr("Move with the sidebar")
            subtext: Tr.tr("Slides a bit to the right when the sidebar opens")
            checked: ShellExtras.parallaxSidebar
            onToggled: ShellExtras.parallaxSidebar = checked
        }

        SectionHeader {
            text: Tr.tr("Widgets")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            enabled: ShellExtras.parallax
            text: Tr.tr("Move the widgets too")
            subtext: Tr.tr("Desktop clock, weather and lyrics move along with the wallpaper")
            checked: ShellExtras.parallaxWidgets
            onToggled: ShellExtras.parallaxWidgets = checked
        }

        SliderRow {
            last: true
            Layout.fillWidth: true
            enabled: ShellExtras.parallax && ShellExtras.parallaxWidgets
            label: Tr.tr("How much the widgets move (100% = same as the wallpaper)")
            // 0..1 = 50%..200%
            value: (ShellExtras.parallaxWidgetsFactor - 0.5) / 1.5
            valueLabel: Math.round(ShellExtras.parallaxWidgetsFactor * 100) + "%"
            onMoved: v => ShellExtras.parallaxWidgetsFactor = Math.round((0.5 + v * 1.5) * 20) / 20
        }
    }
}
