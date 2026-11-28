pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
Singleton {
    function phoneImageFor(nome: string): string {
        return "";
    }
}
