pragma Singleton

import QtQuick
import Quickshell

// camada Eclipse — escrito à mão (ferramentas/widgets/portar-widgets.py não sobrescreve).
// O ii indexa os sites do navegador; aqui só a API que os widgets usam, sem favicons.
Singleton {
    property int revision: 0

    function faviconFor(url: string): string {
        return "";
    }
}
