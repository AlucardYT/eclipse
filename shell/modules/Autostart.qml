import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Abre os apps de ShellExtras.autostart uma vez por sessão do Hyprland.
// O marcador em $XDG_RUNTIME_DIR evita reabrir tudo quando o shell reinicia.
Scope {
    id: root

    function launchAll(): void {
        for (const item of (ShellExtras.autostart ?? [])) {
            if (!item || item.enabled === false)
                continue;
            if (item.command) {
                Quickshell.execDetached(["sh", "-c", item.command]);
            } else if (item.id) {
                const entry = DesktopEntries.heuristicLookup(item.id);
                if (entry)
                    entry.execute();
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", 'm="${XDG_RUNTIME_DIR:-/tmp}/caelestia-autostart-${HYPRLAND_INSTANCE_SIGNATURE:-x}"; [ -e "$m" ] && exit 1; touch "$m"']
        onExited: code => {
            if (code === 0)
                launchTimer.start();
        }
    }

    // Espera o extras.json carregar e o desktop assentar
    Timer {
        id: launchTimer

        interval: 2500
        onTriggered: root.launchAll()
    }

    IpcHandler {
        function run(): void {
            root.launchAll();
        }

        target: "autostart"
    }
}
