pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    function playEvent(event: string, nome: string): void {
        Quickshell.execDetached(["canberra-gtk-play", "-i", nome || "complete", "-d", "eclipse-widgets"]);
    }
}
