pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.utils

Singleton {
    id: root

    property alias enabled: adapter.enabled
    property alias rimsEnabled: adapter.rims
    property alias rimWidth: adapter.rimWidth
    property alias rimStrength: adapter.rimStrength
    property alias rimColour: adapter.rimColour
    property alias accentGlowEnabled: adapter.accentGlow
    property alias focusRingsEnabled: adapter.focusRings
    property alias reducedMotion: adapter.reducedMotion

    readonly property bool rims: enabled && rimsEnabled
    readonly property bool accentGlow: enabled && accentGlowEnabled
    readonly property bool focusRings: enabled && focusRingsEnabled

    readonly property bool light: Colours.light

    readonly property QtObject states: QtObject {
        readonly property real hover: 0.08
        readonly property real focus: 0.1
        readonly property real pressed: 0.1
        readonly property real dragged: 0.16
    }

    readonly property QtObject rim: QtObject {
        readonly property color base: root.rimColour === "primary" ? Colours.palette.m3primary : root.rimColour === "secondary" ? Colours.palette.m3secondary : root.rimColour === "tertiary" ? Colours.palette.m3tertiary : Colours.palette.m3onSurface
        readonly property real boost: root.rimColour === "neutral" ? 1 : 3
        readonly property int width: root.rimWidth
        readonly property color color: Qt.alpha(base, Math.min(1, (root.light ? 0.1 : 0.08) * boost * root.rimStrength))
        readonly property color strong: Qt.alpha(base, Math.min(1, (root.light ? 0.16 : 0.13) * boost * root.rimStrength))
        readonly property color accent: Qt.alpha(Colours.palette.m3primary, root.light ? 0.45 : 0.4)
    }

    readonly property QtObject accentShadow: QtObject {
        readonly property color color: Qt.alpha(Colours.palette.m3primary, root.light ? 0.35 : 0.45)
        readonly property real blur: 16
        readonly property real offsetY: 2
    }

    readonly property QtObject focusRing: QtObject {
        readonly property color color: Colours.palette.m3primary
        readonly property int width: 2
        readonly property int gap: 2
    }

    readonly property QtObject motion: QtObject {
        readonly property real spatialScale: root.reducedMotion ? 0.3 : 1
        readonly property real effectsScale: root.reducedMotion ? 0.7 : 1
        readonly property bool ripple: !root.reducedMotion
        readonly property bool overshoot: !root.reducedMotion
    }

    function isKeyboardFocus(item: Item): bool {
        if (!item || !item.activeFocus)
            return false;
        const reason = item.focusReason;
        if (reason === undefined)
            return item.activeFocusOnTab;
        return reason === Qt.TabFocusReason || reason === Qt.BacktabFocusReason || reason === Qt.ShortcutFocusReason || reason === Qt.OtherFocusReason;
    }

    FileView {
        path: `${Paths.config}/sunrice.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool enabled: true
            property bool rims: true
            property int rimWidth: 1
            property real rimStrength: 1
            property string rimColour: "neutral"
            property bool accentGlow: true
            property bool focusRings: true
            property bool reducedMotion: false
        }
    }
}
