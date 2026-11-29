pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config

Singleton {
    readonly property string corpo: GlobalConfig.appearance.font.body.family
    readonly property string titulo: GlobalConfig.appearance.font.title.family
    readonly property string mono: GlobalConfig.appearance.font.mono.family
    readonly property string relogio: GlobalConfig.appearance.font.clock
}
