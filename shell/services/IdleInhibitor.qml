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
        if (!enabled)
            props.enabledSince = "";
        else if (!props.enabledSince)
            props.enabledSince = new Date().toISOString();
    }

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
            anchors.top: true
            anchors.left: true
            implicitWidth: 1
            implicitHeight: 1
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            mask: Region {}
            WlrLayershell.namespace: "eclipse-idle-inhibitor"
            WlrLayershell.layer: WlrLayer.Overlay
        }
    }

    IpcHandler {
        target: "idleInhibitor"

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
    }
}
