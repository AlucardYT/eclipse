pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// Som de evento (fim do timer, pomodoro) pelo tema de sons do sistema.
Singleton {
    function playEvent(evento: string, nome: string): void {
        Quickshell.execDetached(["canberra-gtk-play", "-i", nome || "complete", "-d", "eclipse-widgets"]);
    }
}
