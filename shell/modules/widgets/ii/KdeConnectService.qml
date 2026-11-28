pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.services
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// O celular pelo Elo (services/Elo.qml) com a API de KDE Connect que os widgets do ii usam.
Singleton {
    readonly property bool available: Elo.running
    readonly property var activeDevice: Elo.connected ? ({ id: "elo", name: Elo.name, reachable: true, charge: Elo.battery ?? -1, isCharging: Elo.charging }) : null
    readonly property string activeDeviceId: Elo.connected ? "elo" : ""
    readonly property string activeDeviceDisplayName: Elo.name
    readonly property bool activeReachable: Elo.connected
    readonly property var devices: activeDevice ? [activeDevice] : []
    readonly property bool scrcpyAvailable: true
    readonly property bool scrcpyRunning: Elo.mirroring
    readonly property bool scrcpyLaunching: false
    readonly property bool adbReachable: Elo.connected

    function sendFile(): void {
        Elo.pickFiles();
    }
    function shareFile(path: string): void {
        Elo.pickFiles();
    }
    function shareUrl(url: string): void {
        Quickshell.clipboardText = url;
        Elo.sendClip();
    }
    function sendClipboard(): void {
        Elo.sendClip();
    }
    function findMyPhone(): void {}
    function focusScrcpyWindow(): void {
        Elo.mirror();
    }
}
