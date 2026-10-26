pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import qs.utils

Singleton {
    id: root

    property alias enabled: props.enabled
    readonly property date enabledSince: props.enabledSince ? new Date(props.enabledSince) : new Date()

    onEnabledChanged: {
        // Ao carregar do arquivo o horário salvo é mantido
        if (!enabled)
            props.enabledSince = "";
        else if (!props.enabledSince)
            props.enabledSince = new Date().toISOString();
    }

    // Salvo em arquivo (PersistentProperties só sobrevive a reload, não a reiniciar o shell)
    FileView {
        id: store

        path: `${Paths.state}/idle-inhibitor.json`
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: props

            property bool enabled
            property string enabledSince
        }
    }

    IdleInhibitor {
        enabled: props.enabled
        window: PanelWindow {
            implicitWidth: 0
            implicitHeight: 0
            color: "transparent"
            mask: Region {}
        }
    }

    IpcHandler {
        function isEnabled(): bool {
            return props.enabled;
        }

        function toggle(): void {
            props.enabled = !props.enabled;
        }

        function enable(): void {
            props.enabled = true;
        }

        function disable(): void {
            props.enabled = false;
        }

        target: "idleInhibitor"
    }
}
