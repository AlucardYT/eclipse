pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    readonly property string config: `${Quickshell.env("HOME")}/.config`
    readonly property string assetsPath: Quickshell.shellPath("modules/widgets/ii/assets")
    readonly property string coverArt: `${Quickshell.env("HOME")}/.cache/eclipse/capas`
    readonly property string wallpaperSwitchScriptPath: ""
    readonly property string recordScriptPath: ""
    readonly property string generatedWallpaperCategoryPath: ""
}
