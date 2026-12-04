import QtQuick
import Quickshell
import Quickshell.Io
import Eclipse
import Eclipse.Config
import qs.components.misc
import qs.services
import qs.modules.settings
import qs.modules.nexus
import qs.modules.elo
import qs.modules.widgets as WidgetsMod

Scope {
    id: root

    property bool launcherInterrupted
    readonly property bool hasFullscreen: Hypr.focusedWorkspace?.toplevels.values.some(t => t.lastIpcObject.fullscreen > 1) ?? false

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "nexus"
        description: "Open nexus"
        onPressed: WindowFactory.create()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "settings"
        description: "Open settings"
        onPressed: SettingsUi.toggle()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "showall"
        description: "Toggle launcher, dashboard and osd"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const v = ShellState.forActive();
            v.launcher = v.dashboard = v.osd = v.utilities = !(v.launcher || v.dashboard || v.osd || v.utilities);
        }
    }

    Variants {
        model: [1, 2, 3, 4]

        // qmllint disable unresolved-type
        CustomShortcut {
            // qmllint enable unresolved-type
            required property int modelData

            name: `dashPage${modelData}`
            description: `Toggle dashboard page ${modelData}`
            onPressed: {
                if (!root.hasFullscreen)
                    DashPanels.toggle(modelData - 1);
            }
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "dashboard"
        description: "Toggle dashboard"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.dashboard = !screenState.dashboard;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "session"
        description: "Toggle session menu"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.session = !screenState.session;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "launcher"
        description: "Toggle launcher"
        onPressed: { console.warn("DBGL press"); root.launcherInterrupted = false }
        onReleased: {
            console.warn("DBGL release", root.launcherInterrupted, root.hasFullscreen);
            if (!root.launcherInterrupted && !root.hasFullscreen) {
                const screenState = ShellState.forActive();
                screenState.launcher = !screenState.launcher;
            }
            root.launcherInterrupted = false;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "launcherInterrupt"
        description: "Interrupt launcher keybind"
        onPressed: root.launcherInterrupted = true
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "sidebar"
        description: "Toggle sidebar"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            Visibilities.initialSidebarTab = "notifications";
            screenState.sidebar = !screenState.sidebar;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "aiAssistant"
        description: "Toggle AI Assistant"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.assistantTab = "ai";
            screenState.assistant = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "assistant"
        description: "Toggle assistant panel (IA, tradutor, mídia, telefone)"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.assistant = !screenState.assistant;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "utilities"
        description: "Toggle utilities"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            if (ShellExtras.sidebarQuick && !ShellExtras.sidebarCalendar && !Recorder.running && Recorder.finishedPath === "" && !QuickShare.isEnabled) {
                screenState.sidebar = !screenState.sidebar;
                return;
            }
            screenState.utilities = !screenState.utilities;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "emoji"
        description: "Open emoji picker"
        onPressed: {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}emoji `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "clipboard"
        description: "Open clipboard history"
        onPressed: {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}clipboard `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "windowSwitcher"
        description: "Open window switcher"
        onPressed: {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}windows `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "wallpaper"
        description: "Open wallpaper picker"
        onPressed: {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}wallpaper `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "keybinds"
        description: "Open keybinds list"
        onPressed: {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}keybinds `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "overview"
        description: "Toggle fullscreen workspace overview"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.overview = !screenState.overview;
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "workspaceOverview"
        description: "Toggle workspace overview"
        onPressed: {
            if (root.hasFullscreen)
                return;
            const screenState = ShellState.forActive();
            screenState.workspaceDrawer = !screenState.workspaceDrawer;
        }
    }

    IpcHandler {
        target: "triagem"

        function abrir(): void {
            WidgetsMod.Triage.abrir();
        }
    }

    Connections {
        target: Elo

        function onAppRequested(): void {
            EloApp.open();
        }
    }

    IpcHandler {
        function toggle(drawer: string): void {
            if (list().split("\n").includes(drawer)) {
                if (root.hasFullscreen && ["launcher", "session", "dashboard"].includes(drawer))
                    return;
                const screenState = ShellState.forActive();
                screenState[drawer] = !screenState[drawer];
            } else {
                console.warn(lc, `Drawer "${drawer}" does not exist`);
            }
        }

        function toggleTab(drawer: string, tab: string): void {
            if (list().split("\n").includes(drawer)) {
                if (root.hasFullscreen && ["launcher", "session", "dashboard"].includes(drawer))
                    return;
                if (drawer === "sidebar" && tab === "ai") {
                    drawer = "assistant";
                }
                if (drawer === "assistant" && tab !== "") {
                    const screenState = ShellState.forActive();
                    if (screenState.assistant && screenState.assistantTab === tab) {
                        screenState.assistant = false;
                    } else {
                        screenState.assistantTab = tab;
                        screenState.assistant = true;
                    }
                    return;
                }
                if (drawer === "sidebar" && tab !== "") {
                    Visibilities.initialSidebarTab = tab;
                    const visibilities = Visibilities.getForActive();
                    visibilities.sidebar = true;
                    return;
                }
                const visibilities = Visibilities.getForActive();
                if (drawer === "dashboard" && tab !== "" && !isNaN(parseInt(tab))) {
                    ShellState.forActive().dashboardTab = parseInt(tab);
                    visibilities.dashboard = true;
                    return;
                }
                visibilities[drawer] = !visibilities[drawer];
            } else {
                console.warn(lc, `Drawer "${drawer}" does not exist`);
            }
        }

        function list(): string {
            const screenState = ShellState.forActive();
            return Object.keys(screenState).filter(k => typeof screenState[k] === "boolean").join("\n");
        }

        function isOpen(drawer: string): string {
            const screenState = ShellState.forActive();
            if (typeof screenState[drawer] !== "boolean")
                return "unknown";
            return screenState[drawer] ? "1" : "0";
        }

        target: "drawers"
    }

    IpcHandler {
        function page(n: int): void {
            DashPanels.toggle(n - 1);
        }

        target: "dashboard"
    }

    IpcHandler {
        function open(): void {
            WindowFactory.create();
        }

        function openPage(p: int, s: int): void {
            WindowFactory.openPage(p, s);
        }

        function close(): void {
            WindowFactory.close();
        }

        target: "nexus"
    }

    IpcHandler {
        function openEmoji(): void {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}emoji `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }

        function openWallpapers(): void {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}wallpaper `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }

        function openClipboard(): void {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}clipboard `;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }

        function openBaixador(link: string): void {
            if (root.hasFullscreen)
                return;
            Visibilities.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}yt ${link ?? ""}`;
            const visibilities = Visibilities.getForActive();
            visibilities.launcher = true;
        }

        function baixar(link: string, formato: string): void {
            if (formato && Downloader.formatos.some(f => f.id === formato))
                Downloader.formato = formato;
            Downloader.baixar(link, false);
        }

        target: "launcher"
    }

    IpcHandler {
        function info(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Info);
        }

        function success(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Success);
        }

        function warn(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Warning);
        }

        function error(title: string, message: string, icon: string): void {
            Toaster.toast(title, message, icon, Toast.Error);
        }

        target: "toaster"
    }

    LoggingCategory {
        id: lc

        name: "eclipse.qml.shortcuts"
        defaultLogLevel: LoggingCategory.Info
    }
}
