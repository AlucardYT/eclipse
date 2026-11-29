pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    function playEvent(evento: string, nome: string): void {
        Quickshell.execDetached(["canberra-gtk-play", "-i", nome || "complete", "-d", "eclipse-widgets"]);
    }
}
