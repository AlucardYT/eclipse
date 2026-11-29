pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Telas: disposição (arrastar), resolução, taxa, escala, rotação, VRR, espelho; workspaces numa subpágina.
// Toda a lógica fica no singleton Telas (o "Manter / Reverter" continua contando com o Nexus fechado).
PageBase {
    id: root

    title: Tr.tr("Displays")
    scrollLocked: Telas.lockPage

    readonly property string sel: Telas.selected
    readonly property var cfg: Telas.draft[sel] ?? null
    readonly property var mon: Telas.monitor(sel)
    readonly property var mode: cfg ? Telas.parseMode(cfg.mode) : null
    readonly property int enabledCount: Telas.placed(Telas.draft).length
    readonly property var logical: cfg ? Telas.logicalSize(cfg) : ({ w: 0, h: 0 })

    function hzLabel(hz: real): string {
        return Tr.tr("%1 Hz").arg(Math.round(hz * 100) / 100);
    }

    Component.onCompleted: Telas.refresh()

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        Variants {
            id: resItems

            model: root.sel ? Telas.resolutionsOf(root.sel) : []

            MenuItem {
                required property var modelData

                text: `${modelData.w} × ${modelData.h}`
                value: `${modelData.w}x${modelData.h}`
            }
        }

        Variants {
            id: rateItems

            model: root.mode ? Telas.ratesOf(root.sel, root.mode.w, root.mode.h) : []

            MenuItem {
                required property real modelData

                text: root.hzLabel(modelData)
                value: modelData
            }
        }

        Variants {
            id: mirrorItems

            model: ["", ...Telas.realMonitors.map(m => m.name).filter(n => n !== root.sel)]

            MenuItem {
                required property string modelData

                text: modelData === "" ? Tr.tr("Don't mirror") : modelData
                value: modelData
            }
        }

        Variants {
            id: vrrItems

            model: [-1, 0, 1, 2]

            MenuItem {
                required property int modelData

                text: [Tr.tr("Hyprland default"), Tr.tr("Off"), Tr.tr("Always on"), Tr.tr("Fullscreen only")][modelData + 1]
                value: modelData
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("Arrangement")
        }

        MonitorCanvas {
            first: true
        }

        ChipsRow {
            visible: Telas.realMonitors.length > 1
            label: Tr.tr("Selected display")
            values: Telas.realMonitors.map(m => m.name)
            labels: Telas.realMonitors.map(m => (Telas.draft[m.name]?.disabled ? Tr.tr("%1 (off)") : Telas.draft[m.name]?.mirror ? Tr.tr("%1 (mirror)") : "%1").arg(m.name))
            current: Telas.selected
            onPicked: v => Telas.selected = v
        }

        RowButton {
            last: true
            icon: "center_focus_strong"
            text: Tr.tr("Identify displays")
            subtext: Tr.tr("Shows each display's name in its corner")
            onClicked: Telas.identify()
        }

        SectionHeader {
            visible: !!root.cfg
            text: root.mon ? `${root.sel} · ${root.mon.make || ""} ${root.mon.model || ""}`.trim() : root.sel
        }

        ToggleRow {
            visible: !!root.cfg
            first: true
            last: !!root.cfg && root.cfg.disabled
            text: Tr.trCtx("Enabled", "feminine")
            subtext: root.cfg && !root.cfg.disabled && root.enabledCount <= 1 ? Tr.tr("It's the only display on") : Tr.tr("Turning off removes the display from the layout and moves its windows")
            checked: !!root.cfg && !root.cfg.disabled
            disabled: Telas.pending || (!!root.cfg && !root.cfg.disabled && root.enabledCount <= 1)
            onToggled: Telas.setField(root.sel, { disabled: !checked })
        }

        SelectRow {
            visible: !!root.cfg && !root.cfg.disabled
            label: Tr.tr("Resolution")
            subtext: root.mode && (root.logical.w !== root.mode.w || root.logical.h !== root.mode.h) ? Tr.tr("Usable area: %1 × %2").arg(root.logical.w).arg(root.logical.h) : ""
            menuItems: resItems.instances
            active: root.mode ? (menuItems.find(i => i.value === `${root.mode.w}x${root.mode.h}`) ?? null) : null
            fallbackText: root.mode ? `${root.mode.w} × ${root.mode.h}` : ""
            onSelected: item => {
                const [w, h] = item.value.split("x").map(Number);
                const rates = Telas.ratesOf(root.sel, w, h);
                const hz = rates.reduce((a, b) => Math.abs(b - root.mode.hz) < Math.abs(a - root.mode.hz) ? b : a, rates[0] ?? 60);
                Telas.setField(root.sel, { mode: Telas.modeString(w, h, hz) });
            }
        }

        SelectRow {
            visible: !!root.cfg && !root.cfg.disabled
            label: Tr.tr("Refresh rate")
            menuItems: rateItems.instances
            active: root.mode ? (menuItems.find(i => Math.abs(i.value - root.mode.hz) < 0.01) ?? null) : null
            fallbackText: root.mode ? root.hzLabel(root.mode.hz) : ""
            onSelected: item => Telas.setField(root.sel, { mode: Telas.modeString(root.mode.w, root.mode.h, item.value) })
        }

        ChipsRow {
            readonly property var scales: root.mode ? Telas.validScales(root.mode.w, root.mode.h) : []

            visible: !!root.cfg && !root.cfg.disabled
            label: Tr.tr("Scale")
            subtext: Tr.tr("Only scales that divide the resolution evenly are shown (no blur)")
            values: scales
            labels: scales.map(s => `${Math.round(s * 1000) / 10}%`)
            current: root.cfg?.scale ?? 1
            onPicked: v => Telas.setField(root.sel, { scale: v })
        }

        ChipsRow {
            visible: !!root.cfg && !root.cfg.disabled
            label: Tr.tr("Rotation")
            values: [0, 1, 2, 3]
            labels: [Tr.tr("Normal"), "90°", "180°", "270°"]
            current: root.cfg?.transform ?? 0
            onPicked: v => Telas.setField(root.sel, { transform: v })
        }

        // Ideia do caelestia-screens: só libera o que o EDID da tela diz que ela aguenta
        ChipsRow {
            visible: !!root.cfg && !root.cfg.disabled
            label: Tr.tr("Color")
            subtext: Telas.edidSummary(root.sel)
            values: ["8", "10", "hdr"]
            labels: ["8-bit", "10-bit", "HDR"]
            disabledValues: [!Telas.supports(root.sel, "10bit") ? "10" : "", !Telas.supports(root.sel, "hdr") ? "hdr" : ""]
            current: root.cfg?.cm === "hdr" ? "hdr" : (root.cfg?.bitdepth === 10 ? "10" : "8")
            onPicked: v => Telas.setField(root.sel, v === "hdr" ? { cm: "hdr", bitdepth: 10 } : { cm: "srgb", bitdepth: v === "10" ? 10 : 8 })
        }

        SelectRow {
            readonly property bool suportado: Telas.supports(root.sel, "vrr")

            visible: !!root.cfg && !root.cfg.disabled
            last: Telas.realMonitors.length <= 1
            enabled: suportado || (root.cfg?.vrr ?? -1) > 0
            opacity: enabled ? 1 : 0.5
            label: Tr.tr("VRR (FreeSync / G-Sync)")
            subtext: suportado ? Tr.tr("Variable refresh rate for this display only") : Tr.tr("This display's EDID reports no VRR range")
            menuItems: vrrItems.instances
            active: menuItems.find(i => i.value === (root.cfg?.vrr ?? -1)) ?? null
            onSelected: item => Telas.setField(root.sel, { vrr: item.value })
        }

        SelectRow {
            visible: !!root.cfg && !root.cfg.disabled && Telas.realMonitors.length > 1
            last: true
            label: Tr.tr("Mirror")
            subtext: Tr.tr("Shows the same image as another display")
            menuItems: mirrorItems.instances
            active: menuItems.find(i => i.value === (root.cfg?.mirror ?? "")) ?? null
            onSelected: item => Telas.setField(root.sel, { mirror: item.value })
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.medium
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                Layout.leftMargin: Tokens.padding.small
                text: Telas.dirty && !Telas.pending ? Tr.tr("Unapplied changes") : ""
                color: Colours.palette.m3outline
                font: Tokens.font.label.small
                elide: Text.ElideRight
            }

            TextButton {
                visible: Telas.dirty && !Telas.pending
                type: TextButton.Text
                isRound: true
                horizontalPadding: Tokens.padding.largeIncreased
                verticalPadding: Tokens.padding.medium
                text: Tr.tr("Undo")
                onClicked: Telas.resetDraft()
            }

            TextButton {
                type: TextButton.Filled
                isRound: true
                horizontalPadding: Tokens.padding.largeIncreased
                verticalPadding: Tokens.padding.medium
                disabled: !Telas.dirty || Telas.pending
                text: Tr.tr("Apply")
                onClicked: Telas.apply()
            }
        }

        SectionHeader {
            text: Tr.tr("Workspaces")
        }

        NavRow {
            first: true
            last: true
            icon: "space_dashboard"
            text: Tr.tr("Manage workspaces")
            subtext: Tr.tr("Move between displays, rename, pin workspaces to a display")
            onClicked: root.nState.openSubPage(1)
        }

        SectionHeader {
            visible: Telas.virtualMonitors.length > 0
            text: Tr.tr("Virtual displays")
        }

        Repeater {
            model: Telas.virtualMonitors

            delegate: InfoRow {
                required property var modelData
                required property int index

                first: index === 0
                last: index === Telas.virtualMonitors.length - 1
                icon: "cast"
                label: modelData.name
                value: `${modelData.width}×${modelData.height} · ${root.hzLabel(modelData.refreshRate)}`
            }
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            Layout.topMargin: Tokens.spacing.small
            visible: Telas.virtualMonitors.length > 0
            text: Tr.tr("Created by streaming (Hermes/Sunshine). Not saved here.")
            color: Colours.palette.m3outline
            font: Tokens.font.label.small
            wrapMode: Text.WordWrap
        }
    }
}
