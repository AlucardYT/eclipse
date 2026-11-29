pragma Singleton

import QtQuick
import Quickshell
import Eclipse.Config

Singleton {
    readonly property bool vertical: GlobalConfig.bar.position === "left" || GlobalConfig.bar.position === "right"
}
