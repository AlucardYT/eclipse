pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Estilo das janelas do Hyprland, exportado pelo ~/.config/caelestia/hypr-user.lua
 * em ~/.config/illogical-impulse/window-style.json a cada reload.
 * Usado para o cheatsheet ter a mesma borda/opacidade/arredondamento dos apps.
 */
Singleton {
    id: root

    property real opacity: 0.95
    property int borderSize: 1
    property int rounding: 15
    property color borderColor: "#e6c6c6c6"

    function apply(text) {
        try {
            const s = JSON.parse(text);
            root.opacity = s.opacity ?? root.opacity;
            root.borderSize = s.borderSize ?? root.borderSize;
            root.rounding = s.rounding ?? root.rounding;
            // Hyprland usa rrggbbaa, o Qt usa #aarrggbb
            const hex = s.borderColor ?? "";
            if (/^[0-9a-fA-F]{8}$/.test(hex))
                root.borderColor = `#${hex.slice(6)}${hex.slice(0, 6)}`;
        } catch (e) {}
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/illogical-impulse/window-style.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
