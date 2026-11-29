pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services
import qs.i18n

Singleton {
    id: root

    property int activeTab: 0
    property string searchQuery: ""
    property int selectedCardIndex: 0
    property int selectedWindowIndex: 0

    readonly property list<string> tabNames: [
        Tr.tr("Workspaces"),
        Tr.tr("Special"),
        Tr.tr("All windows")
    ]

    function reset(): void {
        searchQuery = "";
        selectedCardIndex = 0;
        selectedWindowIndex = 0;
    }

    function getNormalWorkspaces(monitor: HyprlandMonitor): var {
        const monId = monitor?.id ?? -1;
        const focusedId = Hypr.focusedWorkspace?.id ?? -1;

        const list = Hypr.workspaces.values.filter(ws => {
            if (!ws || ws.name.startsWith("special:"))
                return false;
            if (monId >= 0 && ws.monitor && ws.monitor.id !== monId)
                return false;

            const hasWindows = getToplevelsForWorkspace(ws.id).length > 0;
            const isFocused = ws.id === focusedId;

            return hasWindows || isFocused;
        });

        if (Hypr.focusedWorkspace && !Hypr.focusedWorkspace.name.startsWith("special:")) {
            const fw = Hypr.focusedWorkspace;
            const fwMonId = fw.monitor?.id ?? -1;
            if (monId < 0 || fwMonId < 0 || fwMonId === monId) {
                if (!list.some(ws => ws.id === fw.id)) {
                    list.push(fw);
                }
            }
        }

        list.sort((a, b) => a.id - b.id);
        return list;
    }

    function getSpecialWorkspaces(): var {
        const list = Hypr.workspaces.values.filter(ws => {
            if (!ws || !ws.name.startsWith("special:"))
                return false;
            return getToplevelsForWorkspace(ws.id).length > 0;
        });
        list.sort((a, b) => a.name.localeCompare(b.name));
        return list;
    }

    function getToplevelsForWorkspace(wsId: int): var {
        return Hypr.toplevels.values.filter(t => t && t.workspace && t.workspace.id === wsId);
    }

    function getAllToplevels(query: string): var {
        const q = (query ?? "").trim().toLowerCase();
        return Hypr.toplevels.values.filter(t => {
            if (!t || !t.workspace) return false;
            if (!q) return true;

            const title = (t.title ?? "").toLowerCase();
            const cls = (t.lastIpcObject?.class ?? t.lastIpcObject?.initialClass ?? "").toLowerCase();
            const wsName = (t.workspace?.name ?? "").toLowerCase();

            return title.includes(q) || cls.includes(q) || wsName.includes(q);
        });
    }

    function focusWorkspace(wsId: int, callback: var): void {
        Hypr.dispatch(Hypr.usingLua
            ? `hl.dsp.focus({ workspace = "${wsId}" })`
            : `workspace ${wsId}`);
        if (callback) callback();
    }

    function toggleSpecialWorkspace(wsName: string, callback: var): void {
        const cleanName = wsName.startsWith("special:") ? wsName.slice("special:".length) : wsName;
        Hypr.dispatch(Hypr.usingLua
            ? `hl.dsp.workspace.toggle_special("${cleanName}")`
            : `togglespecialworkspace ${cleanName}`);
        if (callback) callback();
    }

    function focusWindow(toplevel: HyprlandToplevel, callback: var): void {
        if (!toplevel) return;
        const addr = toplevel.address;
        const wsId = toplevel.workspace?.id;
        if (wsId !== undefined) {
            Hypr.dispatch(Hypr.usingLua
                ? `hl.dsp.focus({ workspace = "${wsId}" })`
                : `workspace ${wsId}`);
        }
        if (addr) {
            Hypr.dispatch(Hypr.usingLua
                ? `hl.dsp.window.focus({ window = "address:0x${addr}" })`
                : `focuswindow address:0x${addr}`);
        }
        if (callback) callback();
    }

    function closeWindow(toplevel: HyprlandToplevel): void {
        if (!toplevel) return;
        const addr = toplevel.address;
        if (addr) {
            Hypr.dispatch(Hypr.usingLua
                ? `hl.dsp.window.close({ window = "address:0x${addr}" })`
                : `closewindow address:0x${addr}`);
        }
    }

    function moveWindowToWorkspace(toplevel: HyprlandToplevel, wsId: int): void {
        if (!toplevel) return;
        const addr = toplevel.address;
        if (addr) {
            Hypr.dispatch(Hypr.usingLua
                ? `hl.dsp.window.move({ window = "address:0x${addr}", workspace = "${wsId}", follow = false })`
                : `movetoworkspacesilent ${wsId},address:0x${addr}`);
        }
    }

    function createNewWorkspace(callback: var): void {
        const normalWs = Hypr.workspaces.values.filter(ws => ws && !ws.name.startsWith("special:"));
        let nextId = 1;
        if (normalWs.length > 0) {
            const maxId = Math.max(...normalWs.map(w => w.id));
            nextId = maxId + 1;
        }
        Hypr.dispatch(Hypr.usingLua
            ? `hl.dsp.focus({ workspace = "${nextId}" })`
            : `workspace ${nextId}`);
        if (callback) callback();
    }
}
