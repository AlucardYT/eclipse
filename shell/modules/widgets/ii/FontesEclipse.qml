pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config

// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// As fontes do Eclipse (Nexus › Interface) para o Appearance do ii, sem ele importar o
// Eclipse.Config (que tem um "Config" com o mesmo nome do Config do ii).
Singleton {
    readonly property string corpo: GlobalConfig.appearance.font.body.family
    readonly property string titulo: GlobalConfig.appearance.font.title.family
    readonly property string mono: GlobalConfig.appearance.font.mono.family
    readonly property string relogio: GlobalConfig.appearance.font.clock
}
