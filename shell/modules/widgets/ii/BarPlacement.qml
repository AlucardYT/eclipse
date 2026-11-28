pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config

// camada Eclipse — escrito à mão. Se a barra do Eclipse está na vertical (esquerda/direita).
Singleton {
    readonly property bool vertical: GlobalConfig.bar.position === "left" || GlobalConfig.bar.position === "right" // "top"/"bottom" = horizontal
}
