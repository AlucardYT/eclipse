pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Parallax")
    isSubPage: true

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
            checked: Features.on("parallax")
            onToggled: Features.set("parallax", checked)
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: Features.on("parallax")
            label: Tr.tr("Zoom (more zoom = more movement)")
            value: (ShellExtras.parallaxZoom - 1.02) / 0.98
            valueLabel: Math.round(ShellExtras.parallaxZoom * 100) + "%"
            onMoved: v => ShellExtras.parallaxZoom = Math.round((1.02 + v * 0.98) * 100) / 100
        }

        ChipRow {
            enabled: Features.on("parallax")
            label: Tr.tr("Direction")
            values: ["horizontal", "vertical"]
            labels: [Tr.tr("↔ Horizontal"), Tr.tr("↕ Vertical")]
            current: ShellExtras.parallaxDirection === "vertical" ? "vertical" : "horizontal"
            onPicked: v => ShellExtras.parallaxDirection = v
        }

        ToggleRow {
            Layout.fillWidth: true
            enabled: Features.on("parallax")
            text: Tr.tr("Inverted")
            subtext: ShellExtras.parallaxDirection === "vertical"
                ? (ShellExtras.parallaxInvert ? Tr.tr("Next workspace: the view goes up") : Tr.tr("Next workspace: the view goes down"))
                : (ShellExtras.parallaxInvert ? Tr.tr("Next workspace: the view goes left") : Tr.tr("Next workspace: the view goes right"))
            checked: ShellExtras.parallaxInvert
            onToggled: ShellExtras.parallaxInvert = checked
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: Features.on("parallax")
            label: Tr.tr("Workspaces to reach the wallpaper's end")
            value: ShellExtras.parallaxWorkspaces / Parallax.maxWorkspaces
            valueLabel: ShellExtras.parallaxWorkspaces > 0 ? String(ShellExtras.parallaxWorkspaces) : Tr.tr("Automatic (%1)").arg(Parallax.maxWorkspaces)
            onMoved: v => {
                const n = Math.round(v * Parallax.maxWorkspaces);
                ShellExtras.parallaxWorkspaces = n < 2 ? 0 : n;
            }
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: Features.on("parallax")
            label: Tr.tr("Movement duration")
            value: (ShellExtras.parallaxDuration - 150) / 1350
            valueLabel: ShellExtras.parallaxDuration + " ms"
            onMoved: v => ShellExtras.parallaxDuration = Math.round((150 + v * 1350) / 50) * 50
        }

        ToggleRow {
            last: true
            Layout.fillWidth: true
            enabled: Features.on("parallax")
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
            enabled: Features.on("parallax")
            text: Tr.tr("Move the widgets too")
            subtext: Tr.tr("Desktop clock, weather and lyrics move along with the wallpaper")
            checked: ShellExtras.parallaxWidgets
            onToggled: ShellExtras.parallaxWidgets = checked
        }

        SliderRow {
            last: true
            Layout.fillWidth: true
            enabled: Features.on("parallax") && ShellExtras.parallaxWidgets
            label: Tr.tr("How much the widgets move (100% = same as the wallpaper)")
            value: (ShellExtras.parallaxWidgetsFactor - 0.5) / 1.5
            valueLabel: Math.round(ShellExtras.parallaxWidgetsFactor * 100) + "%"
            onMoved: v => ShellExtras.parallaxWidgetsFactor = Math.round((0.5 + v * 1.5) * 20) / 20
        }
    }
}
