pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Eclipse.Config
import qs.services

Singleton {
    id: root

    readonly property var sections: ["estilo", "papel", "widgets", "barra", "dock"]

    property bool ativo: false
    property string monitor: ""
    property string secao: "estilo"
    property string camada: "mesa"
    readonly property bool noBloqueio: camada === "bloqueio" && shown
    onCamadaChanged: Widgets.selecionar([], "")
    property real openProgress: ativo ? 1 : 0
    readonly property bool shown: ativo || openProgress > 0.001

    property string wsAnterior: ""

    property bool panelOpen: true
    property real openness: panelOpen ? 1 : 0

    property bool panelWide: false
    property real panelWidth: panelWide ? 600 : 400

    Behavior on panelWidth {
        NumberAnimation {
            duration: Math.round(420 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }
    readonly property int topStrip: 104
    readonly property int bottomStrip: 64
    readonly property int margin: 24
    readonly property real radiusValue: Tokens.rounding.extraLarge * 1.4
    readonly property color bgColor: Colours.palette.m3surfaceContainerLow

    Behavior on openness {
        NumberAnimation {
            duration: Math.round(380 * Sunrice.motion.spatialScale)
            easing: Tokens.anim.emphasizedDecel
        }
    }

    Behavior on openProgress {
        NumberAnimation {
            duration: Math.round((root.ativo ? 520 : 260) * Sunrice.motion.spatialScale)
            easing: root.ativo ? Tokens.anim.emphasizedDecel : Tokens.anim.emphasizedAccel
        }
    }

    function abrir(secao: string, monitor: string): void {
        if (secao && sections.includes(secao))
            root.secao = secao;
        const m = monitor || Hypr.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        if (!ativo) {
            root.monitor = m;
            const ws = Hypr.focusedWorkspace;
            if (ws && Hypr.focusedMonitor?.name === m && (ws.toplevels?.values?.length ?? 0) > 0 && !ws.name.startsWith("special:")) {
                wsAnterior = String(ws.id);
                const occupiedList = new Set(Hypr.toplevels.values.map(t => t.workspace?.id).filter(i => i !== undefined));
                for (const w of Hyprland.workspaces.values)
                    if (w.monitor && w.monitor.name !== m)
                        occupiedList.add(w.id);
                let livre = 0;
                for (let i = 1; i <= 20 && !livre; i++)
                    if (!occupiedList.has(i))
                        livre = i;
                if (livre)
                    Hypr.focusWorkspace(livre);
                else
                    wsAnterior = "";
            } else {
                wsAnterior = "";
            }
        }
        if (ativo && m && m !== root.monitor) {
            const st0 = _state();
            if (st0)
                st0.dock = false;
            root.monitor = m;
        }
        ativo = true;
        Widgets.editInEditor(root.monitor);
        const st = _state();
        if (st)
            st.dock = true;
    }

    function _state(): var {
        const tela = Quickshell.screens.find(s => s.name === root.monitor);
        return tela ? ShellState.forScreen(tela) : null;
    }

    function fechar(): void {
        if (!ativo)
            return;
        ativo = false;
        camada = "mesa";
        Widgets.stopEditing();
        const st = _state();
        if (st)
            st.dock = false;
        if (wsAnterior) {
            Hypr.focusWorkspace(wsAnterior);
            wsAnterior = "";
        }
    }

    function alternar(secao: string): void {
        if (ativo && (!secao || secao === root.secao))
            fechar();
        else
            abrir(secao, "");
    }

    function barZone(tela: string): int {
        const cfg = GlobalConfig.forScreen(tela);
        return Visibilities.bars.get(tela)?.exclusiveZone ?? (Tokens.sizes.bar.innerWidth + cfg.border.thickness);
    }

    function geometry(tela: string, w: real, h: real): var {
        const p = tela === root.monitor ? root.openProgress : 0;
        if (p <= 0 || w <= 0 || h <= 0)
            return {
                x: 0,
                y: 0,
                s: 1,
                p: 0
            };
        const livre = w - (root.panelWidth + root.margin * 2) * root.openness;
        const lw = Math.max(100, livre - root.margin * 4);
        const lh = Math.max(100, h - root.topStrip - root.bottomStrip);
        const s = Math.min(lw / w, lh / h);
        const cx = (livre - w * s) / 2;
        const cy = root.topStrip + (lh - h * s) / 2;
        return {
            x: cx * p,
            y: cy * p,
            s: 1 + (s - 1) * p,
            p
        };
    }

    function toCard(tela: string, w: real, h: real, px: real, py: real): point {
        const g = geometry(tela, w, h);
        return Qt.point((px - g.x) / (w * g.s), (py - g.y) / (h * g.s));
    }

    IpcHandler {
        target: "editor"

        function abrir(secao: string): void {
            root.abrir(secao, "");
        }

        function abrirEm(secao: string, monitor: string): void {
            root.abrir(secao, monitor);
        }

        function fechar(): void {
            root.fechar();
        }

        function alternar(): void {
            root.alternar("");
        }
    }
}
