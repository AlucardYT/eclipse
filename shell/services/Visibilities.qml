pragma Singleton

import Quickshell
import qs.components
import qs.services

Singleton {
    property string launcherInitialSearch: ""
    property string initialSidebarTab: "notifications"

    function barFor(name: string): var {
        const screen = Screens.screens.find(s => s.name === name);
        return screen ? ShellState.componentsFor(screen)?.bar ?? null : null;
    }

    function getForActive(): ScreenState {
        return ShellState.forActive();
    }
}
