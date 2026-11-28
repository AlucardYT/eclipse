pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Estado global do ii que os widgets consultam, ligado ao do Eclipse onde existe.
Singleton {
    readonly property bool screenLocked: ShellState.telaBloqueada
    readonly property bool lockScreenCentered: false
    readonly property bool editLockLayout: false
    readonly property bool workspaceRestoreInProgress: false
    readonly property bool editMode: Widgets.editando
    readonly property string editModeMonitor: Widgets.monitorEditando
    readonly property bool activeWorkspaceHasWindows: (Hypr.focusedWorkspace?.toplevels?.values?.length ?? 0) > 0
    property bool sidebarLeftOpen: false
    property bool sidebarRightOpen: false
    property bool policiesPanelOpen: false
    property bool dashboardPanelOpen: false
    property bool cheatsheetOpen: false
    property bool notesOpen: false
    property bool mediaControlsOpen: false
    property bool usageOpen: false
    property bool wallpaperSelectorOpen: false
    property bool settingsOpen: false
    property bool sessionOpen: false
    property string widgetTypingOwner: ""
    property var lockSavedWorkspaces: ({})
    property var _editSavedWorkspace: null

    onSidebarLeftOpenChanged: ShellState.forActive().lateral = sidebarLeftOpen

    function toggleOverview(): void {
        const s = ShellState.forActive();
        s.overview = !s.overview;
    }
    function toggleSearchOnly(): void {
        const s = ShellState.forActive();
        s.launcher = !s.launcher;
    }
    // painel do assistente do Eclipse (Super+A): "ai", "tradutor", "midia", "telefone"
    function abrirAssistente(aba: string): void {
        const s = ShellState.forActive();
        s.assistantTab = aba;
        s.assistant = true;
    }
    function abrirWallpapers(): void {
        Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "launcher", "openWallpapers"]);
    }
    // launcher do Eclipse já no modo pedido (clipboard/emojis); o resto abre a busca normal
    function openSearchPanel(tipo) {
        if (tipo === "clipboard")
            Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "launcher", "openClipboard"]);
        else if (tipo === "emojis")
            Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "launcher", "openEmoji"]);
        else
            ShellState.forActive().launcher = true;
    }
    function openNotes(): void {}
    function openUsageApp(): void {}
    function openAudioOutputSettings(): void {
        Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "abrir", "audio", ""]);
    }
    function openEasyEffectsApp(): void {
        Quickshell.execDetached(["easyeffects"]);
    }
}
