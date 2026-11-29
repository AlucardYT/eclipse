pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.widgets.ii

Singleton {
    id: root

    function _semEfeito(args: var): void {}
    property QtObject m3colors
    property QtObject animation
    property QtObject animationCurves
    property QtObject colors
    property QtObject rounding
    property QtObject font
    property QtObject sizes
    property string syntaxHighlightingTheme

    readonly property int windowRounding: {
        let rv = Config.options.appearance.roundingValue;
        if (rv <= 0)
            return 0;
        return Math.round(18 * rv / 24.0);
    }



    property real wallpaperVibrancy: ("#888888"?.hslSaturation + "#888888"?.hslLightness) / 2
    property real autoBackgroundTransparency: {
        let x = wallpaperVibrancy;
        let y = 0.5768 * (x * x) - 0.759 * (x) + 0.2896;
        return Math.max(0, Math.min(0.22, y)) - 0.12 * (m3colors.darkmode ? 0 : 1);
    }
    property real autoContentTransparency: 0.9
    property real backgroundTransparency: Config?.options.appearance.transparency.enable ? Config?.options.appearance.transparency.automatic ? autoBackgroundTransparency : Config?.options.appearance.transparency.backgroundTransparency : 0
    property real contentTransparency: Config?.options.appearance.transparency.enable ? (Config?.options.appearance.transparency.automatic ? autoContentTransparency : Config?.options.appearance.transparency.contentTransparency) : 0

    m3colors: QtObject {
        property bool darkmode: !Colours.light
        property bool transparent: false
        property color m3background: Colours.palette.m3background
        property color m3onBackground: Colours.palette.m3onBackground
        property color m3surface: Colours.palette.m3surface
        property color m3surfaceDim: Colours.palette.m3surfaceDim
        property color m3surfaceBright: Colours.palette.m3surfaceBright
        property color m3surfaceContainerLowest: Colours.palette.m3surfaceContainerLowest
        property color m3surfaceContainerLow: Colours.palette.m3surfaceContainerLow
        property color m3surfaceContainer: Colours.palette.m3surfaceContainer
        property color m3surfaceContainerHigh: Colours.palette.m3surfaceContainerHigh
        property color m3surfaceContainerHighest: Colours.palette.m3surfaceContainerHighest
        property color m3onSurface: Colours.palette.m3onSurface
        property color m3surfaceVariant: Colours.palette.m3surfaceVariant
        property color m3onSurfaceVariant: Colours.palette.m3onSurfaceVariant
        property color m3inverseSurface: Colours.palette.m3inverseSurface
        property color m3inverseOnSurface: Colours.palette.m3inverseOnSurface
        property color m3outline: Colours.palette.m3outline
        property color m3outlineVariant: Colours.palette.m3outlineVariant
        property color m3shadow: Colours.palette.m3shadow
        property color m3scrim: Colours.palette.m3scrim
        property color m3surfaceTint: Colours.palette.m3surfaceTint
        property color m3primary: Colours.palette.m3primary
        property color m3onPrimary: Colours.palette.m3onPrimary
        property color m3primaryContainer: Colours.palette.m3primaryContainer
        property color m3onPrimaryContainer: Colours.palette.m3onPrimaryContainer
        property color m3inversePrimary: Colours.palette.m3inversePrimary
        property color m3secondary: Colours.palette.m3secondary
        property color m3onSecondary: Colours.palette.m3onSecondary
        property color m3secondaryContainer: Colours.palette.m3secondaryContainer
        property color m3onSecondaryContainer: Colours.palette.m3onSecondaryContainer
        property color m3tertiary: Colours.palette.m3tertiary
        property color m3onTertiary: Colours.palette.m3onTertiary
        property color m3tertiaryContainer: Colours.palette.m3tertiaryContainer
        property color m3onTertiaryContainer: Colours.palette.m3onTertiaryContainer
        property color m3error: Colours.palette.m3error
        property color m3onError: Colours.palette.m3onError
        property color m3errorContainer: Colours.palette.m3errorContainer
        property color m3onErrorContainer: Colours.palette.m3onErrorContainer
        property color m3primaryFixed: Colours.palette.m3primaryFixed
        property color m3primaryFixedDim: Colours.palette.m3primaryFixedDim
        property color m3onPrimaryFixed: Colours.palette.m3onPrimaryFixed
        property color m3onPrimaryFixedVariant: Colours.palette.m3onPrimaryFixedVariant
        property color m3secondaryFixed: Colours.palette.m3secondaryFixed
        property color m3secondaryFixedDim: Colours.palette.m3secondaryFixedDim
        property color m3onSecondaryFixed: Colours.palette.m3onSecondaryFixed
        property color m3onSecondaryFixedVariant: Colours.palette.m3onSecondaryFixedVariant
        property color m3tertiaryFixed: Colours.palette.m3tertiaryFixed
        property color m3tertiaryFixedDim: Colours.palette.m3tertiaryFixedDim
        property color m3onTertiaryFixed: Colours.palette.m3onTertiaryFixed
        property color m3onTertiaryFixedVariant: Colours.palette.m3onTertiaryFixedVariant
        property color m3success: Colours.palette.m3success
        property color m3onSuccess: Colours.palette.m3onSuccess
        property color m3successContainer: Colours.palette.m3successContainer
        property color m3onSuccessContainer: Colours.palette.m3onSuccessContainer
        property color term0: Colours.palette.term0
        property color term1: Colours.palette.term1
        property color term2: Colours.palette.term2
        property color term3: Colours.palette.term3
        property color term4: Colours.palette.term4
        property color term5: Colours.palette.term5
        property color term6: Colours.palette.term6
        property color term7: Colours.palette.term7
        property color term8: Colours.palette.term8
        property color term9: Colours.palette.term9
        property color term10: Colours.palette.term10
        property color term11: Colours.palette.term11
        property color term12: Colours.palette.term12
        property color term13: Colours.palette.term13
        property color term14: Colours.palette.term14
        property color term15: Colours.palette.term15
    }

    colors: QtObject {
        property color colSubtext: m3colors.m3outline
        property color colLayer0Base: ColorUtils.mix(m3colors.m3background, m3colors.m3primary, Config.options.appearance.extraBackgroundTint ? 0.99 : 1)
        property color colLayer0: ColorUtils.transparentize(colLayer0Base, root.backgroundTransparency)
        property color colOnLayer0: m3colors.m3onBackground
        property color colLayer0Hover: ColorUtils.transparentize(ColorUtils.mix(colLayer0, colOnLayer0, 0.9, root.contentTransparency))
        property color colLayer0Active: ColorUtils.transparentize(ColorUtils.mix(colLayer0, colOnLayer0, 0.8, root.contentTransparency))
        property color colLayer0Border: ColorUtils.mix(root.m3colors.m3outlineVariant, colLayer0, 0.4)
        property color colLayer1Base: m3colors.m3surfaceContainerLow
        property color colLayer1: ColorUtils.solveOverlayColor(colLayer0Base, colLayer1Base, 1 - root.contentTransparency)
        property color colOnLayer1: m3colors.m3onSurfaceVariant
        property color colOnLayer1Inactive: ColorUtils.mix(colOnLayer1, colLayer1, 0.45)
        property color colLayer1Hover: ColorUtils.transparentize(ColorUtils.mix(colLayer1, colOnLayer1, 0.92), root.contentTransparency)
        property color colLayer1Active: ColorUtils.transparentize(ColorUtils.mix(colLayer1, colOnLayer1, 0.85), root.contentTransparency)
        property color colLayer2Base: m3colors.m3surfaceContainer
        property color colLayer2: ColorUtils.solveOverlayColor(colLayer1Base, colLayer2Base, 1 - root.contentTransparency)
        property color colLayer2Hover: ColorUtils.solveOverlayColor(colLayer1Base, ColorUtils.mix(colLayer2Base, colOnLayer2, 0.90), 1 - root.contentTransparency)
        property color colLayer2Active: ColorUtils.solveOverlayColor(colLayer1Base, ColorUtils.mix(colLayer2Base, colOnLayer2, 0.80), 1 - root.contentTransparency)
        property color colLayer2Disabled: ColorUtils.solveOverlayColor(colLayer1Base, ColorUtils.mix(colLayer2Base, m3colors.m3background, 0.8), 1 - root.contentTransparency)
        property color colOnLayer2: m3colors.m3onSurface
        property color colOnLayer2Disabled: ColorUtils.mix(colOnLayer2, m3colors.m3background, 0.4)
        property color colLayer3Base: m3colors.m3surfaceContainerHigh
        property color colLayer3: ColorUtils.solveOverlayColor(colLayer2Base, colLayer3Base, 1 - root.contentTransparency)
        property color colLayer3Hover: ColorUtils.solveOverlayColor(colLayer2Base, ColorUtils.mix(colLayer3Base, colOnLayer3, 0.90), 1 - root.contentTransparency)
        property color colLayer3Active: ColorUtils.solveOverlayColor(colLayer2Base, ColorUtils.mix(colLayer3Base, colOnLayer3, 0.80), 1 - root.contentTransparency)
        property color colOnLayer3: m3colors.m3onSurface
        property color colLayer4Base: m3colors.m3surfaceContainerHighest
        property color colLayer4: ColorUtils.solveOverlayColor(colLayer3Base, colLayer4Base, 1 - root.contentTransparency)
        property color colLayer4Hover: ColorUtils.solveOverlayColor(colLayer3Base, ColorUtils.mix(colLayer4Base, colOnLayer4, 0.90), 1 - root.contentTransparency)
        property color colLayer4Active: ColorUtils.solveOverlayColor(colLayer3Base, ColorUtils.mix(colLayer4Base, colOnLayer4, 0.80), 1 - root.contentTransparency)
        property color colOnLayer4: m3colors.m3onSurface
        property color colPrimary: m3colors.m3primary
        property color colOnPrimary: m3colors.m3onPrimary
        property color colPrimaryHover: ColorUtils.mix(colors.colPrimary, colLayer1Hover, 0.87)
        property color colPrimaryActive: ColorUtils.mix(colors.colPrimary, colLayer1Active, 0.7)
        property color colPrimaryContainer: m3colors.m3primaryContainer
        property color colPrimaryContainerHover: ColorUtils.mix(colors.colPrimaryContainer, colors.colOnPrimaryContainer, 0.9)
        property color colPrimaryContainerActive: ColorUtils.mix(colors.colPrimaryContainer, colors.colOnPrimaryContainer, 0.8)
        property color colOnPrimaryContainer: m3colors.m3onPrimaryContainer
        property color colSecondary: m3colors.m3secondary
        property color colSecondaryHover: ColorUtils.mix(m3colors.m3secondary, colLayer1Hover, 0.85)
        property color colSecondaryActive: ColorUtils.mix(m3colors.m3secondary, colLayer1Active, 0.4)
        property color colOnSecondary: m3colors.m3onSecondary
        property color colSecondaryContainer: m3colors.m3secondaryContainer
        property color colSecondaryContainerHover: ColorUtils.mix(m3colors.m3secondaryContainer, m3colors.m3onSecondaryContainer, 0.90)
        property color colSecondaryContainerActive: ColorUtils.mix(m3colors.m3secondaryContainer, m3colors.m3onSecondaryContainer, 0.54)
        property color colOnSecondaryContainer: m3colors.m3onSecondaryContainer
        property color colTertiary: m3colors.m3tertiary
        property color colTertiaryHover: ColorUtils.mix(m3colors.m3tertiary, colLayer1Hover, 0.85)
        property color colTertiaryActive: ColorUtils.mix(m3colors.m3tertiary, colLayer1Active, 0.4)
        property color colTertiaryContainer: m3colors.m3tertiaryContainer
        property color colTertiaryContainerHover: ColorUtils.mix(m3colors.m3tertiaryContainer, m3colors.m3onTertiaryContainer, 0.90)
        property color colTertiaryContainerActive: ColorUtils.mix(m3colors.m3tertiaryContainer, colLayer1Active, 0.54)
        property color colOnTertiary: m3colors.m3onTertiary
        property color colOnTertiaryContainer: m3colors.m3onTertiaryContainer
        property color colBackgroundSurfaceContainer: ColorUtils.transparentize(m3colors.m3surfaceContainer, root.backgroundTransparency)
        property color colBackgroundSurfaceContainerAccent: ColorUtils.transparentize(
            ColorUtils.mix(m3colors.m3surfaceContainer, m3colors.m3primaryContainer,
                           1.0 - (Config.options.search.appearance.accentPanels ? Config.options.search.appearance.accentStrength : 0.0)),
            root.backgroundTransparency)
        property color colSurfaceContainerLow: ColorUtils.solveOverlayColor(m3colors.m3background, m3colors.m3surfaceContainerLow, 1 - root.contentTransparency)
        property color colSurfaceContainer: ColorUtils.solveOverlayColor(m3colors.m3surfaceContainerLow, m3colors.m3surfaceContainer, 1 - root.contentTransparency)
        property color colSurfaceContainerHigh: ColorUtils.solveOverlayColor(m3colors.m3surfaceContainer, m3colors.m3surfaceContainerHigh, 1 - root.contentTransparency)
        property color colSurfaceContainerHighest: ColorUtils.solveOverlayColor(m3colors.m3surfaceContainerHigh, m3colors.m3surfaceContainerHighest, 1 - root.contentTransparency)
        property color colSurfaceContainerHighestHover: ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.95)
        property color colSurfaceContainerHighestActive: ColorUtils.mix(m3colors.m3surfaceContainerHighest, m3colors.m3onSurface, 0.85)
        property color colOnSurface: m3colors.m3onSurface
        property color colOnSurfaceVariant: m3colors.m3onSurfaceVariant
        property color colTooltip: m3colors.m3surfaceContainerHigh
        property color colOnTooltip: m3colors.m3onSurface
        property color colScrim: ColorUtils.transparentize(m3colors.m3scrim, 0.5)
        property color colShadow: ColorUtils.transparentize(m3colors.m3shadow, 0.7)
        property color colOutline: m3colors.m3outline
        property color colOutlineVariant: m3colors.m3outlineVariant
        property color colError: m3colors.m3error
        property color colErrorHover: ColorUtils.mix(m3colors.m3error, colLayer1Hover, 0.85)
        property color colErrorActive: ColorUtils.mix(m3colors.m3error, colLayer1Active, 0.7)
        property color colOnError: m3colors.m3onError
        property color colErrorContainer: m3colors.m3errorContainer
        property color colErrorContainerHover: ColorUtils.mix(m3colors.m3errorContainer, m3colors.m3onErrorContainer, 0.90)
        property color colErrorContainerActive: ColorUtils.mix(m3colors.m3errorContainer, m3colors.m3onErrorContainer, 0.70)
        property color colOnErrorContainer: m3colors.m3onErrorContainer
    }

    rounding: QtObject {
        property real scale: {
            let rv = Config.options.appearance.roundingValue;
            if (rv > 0)
                return rv / 24.0;
            if (rv < 0)
                return 1.0;
            return 0.0;
        }

        property int unsharpen: Math.round(2 * scale)
        property int unsharpenmore: Math.round(6 * scale)
        property int verysmall: Math.round(8 * scale)
        property int small: Math.round(12 * scale)
        property int normal: Math.round(17 * scale)
        property int large: Math.round(24 * scale)
        property int verylarge: Math.round(32 * scale)
        property int full: scale === 0 ? 0 : 9999
        property int screenRounding: {
            if (scale === 0)
                return 0;

            if (BarInteraction.cornerStyle === 1 || BarInteraction.cornerStyle === 3 || BarInteraction.cornerStyle === 0) {
                const isVertical = BarPlacement.vertical;
                const barDim = isVertical
                    ? (root.sizes?.baseVerticalBarWidth ?? Config.options?.bar?.sizes?.width ?? 44)
                    : (root.sizes?.baseBarHeight ?? Config.options?.bar?.sizes?.height ?? 40);
                const barRadius = Math.round(barDim / 2);
                const barMargin = (BarInteraction.cornerStyle === 1)
                    ? (root.sizes?.hyprlandGapsOut ?? Config.options?.appearance?.gapsOut ?? 5)
                    : 0;
                return barRadius + barMargin;
            }

            return large;
        }
        property int windowRounding: root.windowRounding
    }

    property color activeBorderColor: {
        let type = Config.options.appearance.borderColorType;
        if (type === "secondary")
            return colors.colSecondary;
        if (type === "tertiary")
            return colors.colTertiary;
        if (type === "primaryContainer")
            return colors.colPrimaryContainer;
        if (type === "surface")
            return colors.colOutlineVariant;
        return colors.colPrimary;
    }

    function pushBorderColor(): void {
        let colorStr = root.activeBorderColor.toString();
        let rgb = "";
        if (colorStr.startsWith("#")) {
            let hex = colorStr.substring(1);
            rgb = hex.length === 8 ? hex.substring(2) : hex;
        }
        if (rgb === "")
            return;
        let hyprColor = "rgba(" + rgb + "AA)";
        root._semEfeito(["hyprctl", "eval", "hl.config({ general = { ['col.active_border'] = '" + hyprColor + "' }, group = { ['col.border_active'] = '" + hyprColor + "', groupbar = { ['col.active'] = '" + hyprColor + "' } } })"]);
    }

    function pushBorderSize(): void {
        root._semEfeito(["hyprctl", "eval", "hl.config({ general = { border_size = " + (root.borderless ? "0" : root.borderWidth) + " } })"]);
    }

    Timer {
        id: hyprctlBorderTimer
        interval: 100
        repeat: false
        onTriggered: {
            if (!Config.ready)
                return;
            root.pushBorderColor();
        }
    }

    onActiveBorderColorChanged: {
        if (Config.ready) {
            hyprctlBorderTimer.restart();
        }
    }

    property bool borderless: Config.options.appearance.borderless ?? false
    onBorderlessChanged: {
        if (Config.ready) {
            root.pushBorderSize();
        }
    }

    property int borderWidth: Config.options.appearance.borderWidth ?? 2
    onBorderWidthChanged: {
        if (Config.ready && !borderless) {
            root.pushBorderSize();
        }
    }
    property int blurSize: Config.options.appearance.blurSize ?? 8
    readonly property string blurConfigScript: ""
    onBlurConfigScriptChanged: root.scheduleBlurUpdate()
    readonly property string compositorBlurMode: Config.options.appearance.blur?.mode ?? "live"
    readonly property bool compositorBlurOff: root.compositorBlurMode === "off"
    onCompositorBlurOffChanged: {
        if (Config.ready && !root.compositorBlurOff)
            root._semEfeito(["sh", "-c", "hyprctl getoption animations:enabled -j | grep -qE '\"(int|bool)\": *(0|false)' "
                + "|| hyprctl eval 'hl.config({ decoration = { blur = { enabled = true } } })'"]);
    }
    onCompositorBlurModeChanged: root.pushHyprlandLayerRules()
    readonly property bool opaqueWindows: Config.options.appearance.blur?.opaqueWindows ?? false
    onOpaqueWindowsChanged: root.pushHyprlandLayerRules()
    readonly property bool appWindowBlur: Config.options.appearance.blur?.appWindows ?? true
    onAppWindowBlurChanged: root.pushHyprlandLayerRules()
    onShellTransparentChanged: root.pushHyprlandLayerRules()
    property bool _blurUpdatePending: false
    property bool _blurLayerRulesPending: false

    function scheduleBlurUpdate() {
        if (!Config.ready)
            return;
        root._blurUpdatePending = true;
        if (!hyprlandBlurTimer.running && !hyprlandBlurProcess.running)
            hyprlandBlurTimer.start();
    }

    Timer {
        id: hyprlandBlurTimer
        interval: 50
        repeat: false
        onTriggered: {
            if (!Config.ready || (!root._blurUpdatePending && !root._blurLayerRulesPending) || hyprlandBlurProcess.running)
                return;
            const script = (root._blurUpdatePending ? root.blurConfigScript : "")
                + (root._blurLayerRulesPending ? " " + root.getLayerRulesScript() : "");
            root._blurUpdatePending = false;
            root._blurLayerRulesPending = false;
            hyprlandBlurProcess.command = ["hyprctl", "eval", script];
            void 0;
        }
    }

    Process {
        id: hyprlandBlurProcess
        stdout: StdioCollector { id: hyprlandBlurOutput }
        stderr: StdioCollector { id: hyprlandBlurError }
        onRunningChanged: {
            if (!running && (root._blurUpdatePending || root._blurLayerRulesPending) && Config.ready)
                hyprlandBlurTimer.start();
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("[Appearance] Could not apply Hyprland blur settings (exit " + exitCode + "): "
                    + (hyprlandBlurError.text || hyprlandBlurOutput.text).trim());
        }
    }

    property real ignoreAlpha: Config.options.appearance.ignoreAlpha ?? 0.2
    readonly property bool shellTransparent: Config.options?.appearance?.transparency?.enable ?? false
    readonly property real layerIgnoreAlpha: root.shellTransparent ? root.ignoreAlpha : Math.max(root.ignoreAlpha, 0.31)

    readonly property real barIgnoreAlpha: (Config.options?.bar?.barBackgroundStyle ?? 1) === 0
        ? Math.max(0, 1 - root.contentTransparency - 0.01)
        : root.islandIgnoreAlpha
    readonly property real bodyAlpha: Math.max(0, 1 - root.backgroundTransparency)
    readonly property real islandIgnoreAlpha: Math.min(root.shellTransparent ? Math.max(root.ignoreAlpha, 0.65 * root.bodyAlpha) : 1, Math.max(0, root.bodyAlpha - 0.01))

    property bool dockOnFrameBand: false
    property int dockPopupsOpen: 0
    readonly property real dockIgnoreAlpha: root.dockOnFrameBand && root.dockPopupsOpen <= 0 ? 0.99 : Math.max(0, 1 - root.backgroundTransparency - 0.01)

    readonly property bool popupBlurEnabled: (Config.options?.appearance?.transparency?.enable ?? false) && (Config.options?.appearance?.transparency?.popups ?? false)
    readonly property real popupIgnoreAlpha: Math.min(root.layerIgnoreAlpha, Math.max(0, 1 - root.backgroundTransparency - 0.01))

    property real widgetBackgroundAlpha: 1
    property var widgetSelfBlurScreens: ({})
    function setWidgetSelfBlur(screenName: string, active: bool): void {
        if (screenName === "" || root.widgetSelfBlurScreens[screenName] === active)
            return;
        const next = Object.assign({}, root.widgetSelfBlurScreens);
        next[screenName] = active;
        root.widgetSelfBlurScreens = next;
    }
    function forgetWidgetScreen(screenName: string): void {
        if (!(screenName in root.widgetSelfBlurScreens))
            return;
        const next = Object.assign({}, root.widgetSelfBlurScreens);
        delete next[screenName];
        root.widgetSelfBlurScreens = next;
    }
    property var desktopGlassScreens: ({})
    function setDesktopGlass(screenName: string, active: bool): void {
        if (screenName === "" || (root.desktopGlassScreens[screenName] === true) === active)
            return;
        const next = Object.assign({}, root.desktopGlassScreens);
        if (active)
            next[screenName] = true;
        else
            delete next[screenName];
        root.desktopGlassScreens = next;
    }
    readonly property real desktopGlassAlpha: Math.max(0.4, root.ignoreAlpha + 0.08)
    readonly property bool backgroundWidgetsTranslucent: root.widgetBackgroundAlpha > 0.01 && root.widgetBackgroundAlpha < 0.99
    readonly property real backgroundWidgetsIgnoreAlpha: Math.min(root.ignoreAlpha, Math.max(0, root.widgetBackgroundAlpha - 0.01))
    readonly property string backgroundWidgetsRules: {
        let out = "";
        for (const screen of Object.keys(root.widgetSelfBlurScreens)) {
            const blur = (root.backgroundWidgetsTranslucent || root.desktopGlassScreens[screen] === true) && root.widgetSelfBlurScreens[screen] !== true;
            out += "hl.layer_rule({ name = 'ii:appearance:background-widgets:" + screen + "', match = { namespace = '^quickshell:backgroundWidgets:" + screen + "$' }, blur = "
                + (blur ? "true" : "false") + ", ignore_alpha = " + root.backgroundWidgetsIgnoreAlpha + " }) ";
        }
        return out;
    }

    function getLayerRulesScript(): string {
        var a = root.layerIgnoreAlpha;
        var barA = root.barIgnoreAlpha;
        var script = "";
        const xray = root.compositorBlurMode === "xray" ? "true" : "false";
        script += "hl.layer_rule({ name = 'ii:appearance:layers', match = { namespace = 'quickshell.*' }, blur = true, blur_popups = true, xray = " + xray + ", ignore_alpha = " + a + " }) ";
        const panelBlur = root.shellTransparent ? "true" : "false";
        script += "hl.layer_rule({ name = 'ii:appearance:panels', match = { namespace = '^quickshell:(topLayer|verticalBar)$' }, blur = " + panelBlur + " }) ";
        if (root.popupBlurEnabled) {
            var popupA = root.popupIgnoreAlpha;
            script += "hl.layer_rule({ name = 'ii:appearance:popup-family', match = { namespace = 'quickshell:.*[pP]opup' }, blur = true, blur_popups = true, ignore_alpha = " + popupA + " }) ";
            script += "hl.layer_rule({ name = 'ii:appearance:popup', match = { namespace = 'quickshell:popup' }, blur = true, blur_popups = true, ignore_alpha = " + popupA + " }) ";
        } else {
            script += "hl.layer_rule({ name = 'ii:appearance:popup-family', match = { namespace = 'quickshell:.*[pP]opup' }, blur = false, blur_popups = false, ignore_alpha = 0.5 }) ";
            script += "hl.layer_rule({ name = 'ii:appearance:popup', match = { namespace = 'quickshell:popup' }, blur = false, blur_popups = false, ignore_alpha = 0.5 }) ";
        }
        script += "hl.layer_rule({ name = 'ii:appearance:bar', match = { namespace = 'quickshell:bar' }, blur = " + panelBlur + ", xray = " + xray + ", ignore_alpha = " + barA + " }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:dock', match = { namespace = 'quickshell:dock' }, blur = " + panelBlur + ", xray = " + xray + ", ignore_alpha = " + root.dockIgnoreAlpha + " }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:island', match = { namespace = 'quickshell:floatingNotch' }, blur = " + panelBlur + ", xray = " + xray + ", ignore_alpha = " + root.islandIgnoreAlpha + " }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:sidebars', match = { namespace = '^quickshell:sidebar(Left|Right)$' }, blur = " + panelBlur + ", xray = " + xray + ", ignore_alpha = " + root.islandIgnoreAlpha + " }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:background', match = { namespace = 'quickshell:background' }, blur = false }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:idle-dim', match = { namespace = '^quickshell:idleDim$' }, blur = false }) ";
        script += root.backgroundWidgetsRules;
        script += "hl.layer_rule({ name = 'ii:appearance:media-mode', match = { namespace = 'quickshell:mediaMode' }, blur = " + (root.mediaModeImmersive ? "false" : "true") + " }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:corners', match = { namespace = 'quickshell:screenCorners' }, order = 10 }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:session', match = { namespace = 'quickshell:session' }, blur = true, ignore_alpha = 0.0 }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:task-view', match = { namespace = 'quickshell:wTaskView' }, blur = true, ignore_alpha = 0.0 }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:overview-transition', match = { namespace = 'quickshell:overviewWindowTransition' }, blur = false }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:workspace-overlay', match = { namespace = 'quickshell:workspaceBlurOverlay' }, blur = true, ignore_alpha = 0.0, order = -1, animation = 'fade' }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:notification-animation', match = { namespace = 'quickshell:notificationPopup' }, no_anim = true, order = -2 }) ";
        script += "hl.layer_rule({ name = 'ii:appearance:window-animation-overlays', match = { namespace = '^quickshell:(usage|modes|cheatsheet)$' }, no_anim = true }) ";
        script += root.opaqueWindows
            ? "hl.window_rule({ name = 'ii:appearance:opaque-windows', match = { class = '.*' }, opacity = '1.0 override 1.0 override 1.0 override', opaque = true }) "
            : "hl.window_rule({ name = 'ii:appearance:opaque-windows', match = { class = '^ii-no-window-has-this-class$' } }) ";
        script += "hl.window_rule({ name = 'ii:appearance:settings', match = { title = '^(illogical-impulse Settings)$' }, no_blur = false }) ";
        script += root.appWindowBlur
            ? "hl.window_rule({ name = 'ii:appearance:no-window-blur', match = { class = '^ii-no-window-has-this-class$' } }) "
            : "hl.window_rule({ name = 'ii:appearance:no-window-blur', match = { class = '.*' }, no_blur = true }) ";
        return script;
    }

    function pushHyprlandLayerRules() {
        if (Config.ready) {
            root._blurLayerRulesPending = true;
            if (!hyprlandBlurTimer.running && !hyprlandBlurProcess.running)
                hyprlandBlurTimer.start();
        }
    }

    onIgnoreAlphaChanged: root.pushHyprlandLayerRules()
    onBarIgnoreAlphaChanged: root.pushHyprlandLayerRules()
    onDockIgnoreAlphaChanged: root.pushHyprlandLayerRules()
    onBackgroundWidgetsRulesChanged: root.pushHyprlandLayerRules()
    onPopupBlurEnabledChanged: root.pushHyprlandLayerRules()
    onPopupIgnoreAlphaChanged: root.pushHyprlandLayerRules()
    readonly property bool mediaModeImmersive: Config.options?.background?.mediaMode?.immersive ?? false
    onMediaModeImmersiveChanged: root.pushHyprlandLayerRules()

    Connections {
        target: Config.options?.appearance?.transparency ?? null
        function onPopupsChanged() { root.pushHyprlandLayerRules(); }
        function onEnableChanged() { root.pushHyprlandLayerRules(); }
    }

    property bool _isApplyingRules: false
    property bool _rulesReapplyPending: false

    property bool _isApplyingBorder: false
    property bool _borderReapplyPending: false

    Timer {
        id: hyprlandBorderCooldownTimer
        interval: 150
        repeat: false
        onTriggered: {
            root._isApplyingBorder = false;
            if (!root._borderReapplyPending)
                return;
            root._borderReapplyPending = false;
            root.applyHyprlandBorder();
        }
    }

    function applyHyprlandBorder() {
        if (!Config.ready)
            return;
        if (root._isApplyingBorder) {
            root._borderReapplyPending = true;
            return;
        }
        root._isApplyingBorder = true;
        hyprlandBorderCooldownTimer.restart();
        root.pushBorderSize();
        root.pushBorderColor();
    }

    Timer {
        id: hyprlandRuleCooldownTimer
        interval: 3000
        repeat: false
        onTriggered: {
            root._isApplyingRules = false;
            if (!root._rulesReapplyPending)
                return;
            root._rulesReapplyPending = false;
            root.applyHyprlandRules();
        }
    }

    function applyHyprlandRules() {
        if (!Config.ready || root._isApplyingRules)
            return;
        root._isApplyingRules = true;
        hyprlandRuleCooldownTimer.restart();

        root._semEfeito(["hyprctl", "eval", "hl.config({ decoration = { rounding = " + root.windowRounding + " } })"]);
        root.scheduleBlurUpdate();
        root.pushHyprlandLayerRules();

        root.applyHyprlandBorder();

        if (Config.options.appearance.gapsIn !== undefined) {
            root._semEfeito(["hyprctl", "eval", "hl.config({ general = { gaps_in = '" + root.effectiveGapsIn + "' } })"]);
        }
        if (Config.options.appearance.gapsOut !== undefined) {
            root._semEfeito(["hyprctl", "eval", "hl.config({ general = { gaps_out = '" + Config.options.appearance.gapsOut + "' } })"]);
        }

        let wsStyle = (Config.options.background?.parallax?.vertical ?? false) ? "slidevert" : "slide";
        root._semEfeito(["hyprctl", "eval", "hl.animation({ leaf = 'workspaces', enabled = true, speed = 7, bezier = 'menu_decel', style = '" + wsStyle + "' })"]);
    }



    Timer {
        id: startupRoundingTimer
        interval: 1500
        running: Config.ready
        repeat: false
        onTriggered: {
            root.applyHyprlandRules();
        }
    }

    property int gapsIn: Config.options.appearance.gapsIn ?? 4
    readonly property int effectiveGapsIn: (undefined && (Config.options?.tablet?.windows?.splitHandles ?? true))
        ? Math.max(root.gapsIn, Math.ceil((Config.options?.tablet?.windows?.splitHandleWidth ?? 12) / 2)
            + Math.max(0, Config.options?.tablet?.windows?.splitHandleSpacing ?? 4))
        : root.gapsIn
    onEffectiveGapsInChanged: {
        if (Config.ready) {
            root._semEfeito(["hyprctl", "eval", "hl.config({ general = { gaps_in = '" + root.effectiveGapsIn + "' } })"]);
        }
    }

    property int gapsOut: Config.options.appearance.gapsOut ?? 5
    onGapsOutChanged: {
        if (Config.ready) {
            root._semEfeito(["hyprctl", "eval", "hl.config({ general = { gaps_out = '" + gapsOut + "' } })"]);
        }
    }

    font: QtObject {
        property QtObject family: QtObject {
            property string main: FontesEclipse.corpo || Config.options.appearance.fonts.main
            property string numbers: FontesEclipse.relogio || Config.options.appearance.fonts.numbers
            property string title: FontesEclipse.titulo || Config.options.appearance.fonts.title
            property string iconMaterial: "Material Symbols Rounded"
            property string iconNerd: Config.options.appearance.fonts.iconNerd
            property string monospace: FontesEclipse.mono || Config.options.appearance.fonts.monospace
            property string reading: FontesEclipse.corpo || Config.options.appearance.fonts.reading
            property string expressive: FontesEclipse.titulo || Config.options.appearance.fonts.expressive
        }
        property QtObject variableAxes: QtObject {
            property var main: ({
                    "wght": 450,
                    "wdth": 100,
                    "ROND": Config.options.appearance.fonts.roundnessFull ? 100 : 0
                })
            property var numbers: ({
                    "wght": 450,
                    "ROND": Config.options.appearance.fonts.roundnessFull ? 100 : 0
                })
            property var title: ({
                    "wght": 550
                    ,
                    "ROND": Config.options.appearance.fonts.roundnessFull ? 100 : 0
                })
            property var rounded: ({
                    "wght": 450,
                    "wdth": 100,
                    "ROND": 100
                })
            property var titleRounded: ({
                    "wght": 550,
                    "ROND": 100
                })

            readonly property int steps: 3
            function snap(t: real): real {
                return Math.round(Math.max(0, Math.min(1, t)) * steps) / steps;
            }
            function blend(from: real, to: real, t: real): real {
                return Math.round(from + (to - from) * snap(t));
            }
            function blendIn(from: real, to: real, t: real, n: int): real {
                return Math.round(from + (to - from) * Math.round(Math.max(0, Math.min(1, t)) * n) / n);
            }
        }
        property QtObject pixelSize: QtObject {
            property int smallest: 10
            property int smaller: 12
            property int smallie: 13
            property int small: 15
            property int normal: 16
            property int large: 17
            property int larger: 19
            property int huge: 22
            property int hugeass: 23
            property int title: huge
        }
    }

    readonly property real animMultiplier: Config.options?.appearance?.animationMultiplier ?? 1.0
    readonly property bool reducedMotion: root.animMultiplier <= 0.25

    animationCurves: QtObject {
        readonly property list<real> expressiveFastSpatial: [0.42, 1.67, 0.21, 0.90, 1, 1]
        readonly property list<real> expressiveDefaultSpatial: [0.38, 1.21, 0.22, 1.00, 1, 1]
        readonly property list<real> expressiveSlowSpatial: [0.39, 1.29, 0.35, 0.98, 1, 1]
        readonly property list<real> expressiveEffects: [0.34, 0.80, 0.34, 1.00, 1, 1]
        readonly property list<real> emphasized: [0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82, 0.25, 1, 1, 1]
        readonly property list<real> emphasizedFirstHalf: [0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82]
        readonly property list<real> emphasizedLastHalf: [5 / 24, 0.82, 0.25, 1, 1, 1]
        readonly property list<real> emphasizedAccel: [0.3, 0, 0.8, 0.15, 1, 1]
        readonly property list<real> emphasizedDecel: [0.05, 0.7, 0.1, 1, 1, 1]
        readonly property list<real> standard: [0.2, 0, 0, 1, 1, 1]
        readonly property list<real> standardAccel: [0.3, 0, 1, 1, 1, 1]
        readonly property list<real> standardDecel: [0, 0, 0, 1, 1, 1]
        readonly property real expressiveFastSpatialDuration: 350
        readonly property real expressiveDefaultSpatialDuration: 500
        readonly property real expressiveSlowSpatialDuration: 650
        readonly property real expressiveEffectsDuration: 200
    }

    animation: QtObject {
        property QtObject elementMove: QtObject {
            property int duration: Math.round(animationCurves.expressiveDefaultSpatialDuration * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveDefaultSpatial
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMove.duration
                    easing.type: root.animation.elementMove.type
                    easing.bezierCurve: root.animation.elementMove.bezierCurve
                }
            }
        }

        property QtObject elementMoveSmall: QtObject {
            property int duration: Math.round(animationCurves.expressiveFastSpatialDuration * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveFastSpatial
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMoveSmall.duration
                    easing.type: root.animation.elementMoveSmall.type
                    easing.bezierCurve: root.animation.elementMoveSmall.bezierCurve
                }
            }
        }

        property QtObject elementMoveEnter: QtObject {
            property int duration: Math.round(400 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedDecel
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveEnter.duration
                    easing.type: root.animation.elementMoveEnter.type
                    easing.bezierCurve: root.animation.elementMoveEnter.bezierCurve
                }
            }
        }

        property QtObject elementMoveExit: QtObject {
            property int duration: Math.round(200 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedAccel
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveExit.duration
                    easing.type: root.animation.elementMoveExit.type
                    easing.bezierCurve: root.animation.elementMoveExit.bezierCurve
                }
            }
        }

        property QtObject popupEnter: QtObject {
            property int duration: Math.round(280 * root.animMultiplier)
        }

        property QtObject popupExit: QtObject {
            property int duration: Math.round(150 * root.animMultiplier)
        }

        property QtObject elementMoveSlow: QtObject {
            property int duration: Math.round(animationCurves.expressiveEffectsDuration * 2.5 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveEffects
            property int velocity: 850
            property Component colorAnimation: Component {
                ColorAnimation {
                    duration: root.animation.elementMoveSlow.duration
                    easing.type: root.animation.elementMoveSlow.type
                    easing.bezierCurve: root.animation.elementMoveSlow.bezierCurve
                }
            }
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveSlow.duration
                    easing.type: root.animation.elementMoveSlow.type
                    easing.bezierCurve: root.animation.elementMoveSlow.bezierCurve
                }
            }
        }

        property QtObject elementMoveFast: QtObject {
            property int duration: Math.round(animationCurves.expressiveEffectsDuration * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveEffects
            property int velocity: 850
            property Component colorAnimation: Component {
                ColorAnimation {
                    duration: root.animation.elementMoveFast.duration
                    easing.type: root.animation.elementMoveFast.type
                    easing.bezierCurve: root.animation.elementMoveFast.bezierCurve
                }
            }
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementMoveFast.duration
                    easing.type: root.animation.elementMoveFast.type
                    easing.bezierCurve: root.animation.elementMoveFast.bezierCurve
                }
            }
        }

        property QtObject elementMoveSnap: QtObject {
            property int duration: Math.round(150 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveFastSpatial
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.elementMoveSnap.duration
                    easing.type: root.animation.elementMoveSnap.type
                    easing.bezierCurve: root.animation.elementMoveSnap.bezierCurve
                }
            }
        }

        property QtObject elementResize: QtObject {
            property int duration: Math.round(300 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasized
            property int velocity: 650
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.elementResize.duration
                    easing.type: root.animation.elementResize.type
                    easing.bezierCurve: root.animation.elementResize.bezierCurve
                }
            }
        }

        property QtObject barResize: QtObject {
            property int duration: Math.round(280 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.emphasizedDecel
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.barResize.duration
                    easing.type: root.animation.barResize.type
                    easing.bezierCurve: root.animation.barResize.bezierCurve
                }
            }
        }

        property QtObject dashboardIndicatorResize: QtObject {
            property int duration: Math.round(420 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.standard
        }

        property QtObject dashboardIndicatorPop: QtObject {
            property int enterDuration: Math.round(360 * root.animMultiplier)
            property int exitDuration: Math.round(280 * root.animMultiplier)
            property int cueDelay: Math.round(90 * root.animMultiplier)
            property int exitHoldDuration: Math.round(220 * root.animMultiplier)
            property int enterType: Easing.OutBack
            property real enterOvershoot: 1.18
            property int exitType: Easing.BezierSpline
            property list<real> exitCurve: animationCurves.emphasizedAccel
        }

        property QtObject shellEdgeSlide: QtObject {
            property int exitDuration: Math.round(260 * root.animMultiplier)
            property int enterDuration: Math.round(420 * root.animMultiplier)
            property int swapHold: Math.round(90 * root.animMultiplier)
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.shellEdgeSlide.enterDuration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root.animationCurves.emphasized
                }
            }
        }

        property QtObject sidebarSlide: QtObject {
            property int enterDuration: Math.round(500 * root.animMultiplier)
            property int exitDuration: Math.round(500 * root.animMultiplier)
            property list<real> enterCurve: root.animationCurves.emphasized
            property list<real> exitCurve: root.animationCurves.emphasized
            property int parallaxDuration: Math.round(700 * root.animMultiplier)
            property list<real> parallaxCurve: root.animationCurves.emphasized
        }

        property QtObject clickBounce: QtObject {
            property int duration: Math.round(400 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: animationCurves.expressiveDefaultSpatial
            property int velocity: 850
            property Component numberAnimation: Component {
                NumberAnimation {
                    alwaysRunToEnd: true
                    duration: root.animation.clickBounce.duration
                    easing.type: root.animation.clickBounce.type
                    easing.bezierCurve: root.animation.clickBounce.bezierCurve
                }
            }
        }

        property QtObject dockMagnificationScale: QtObject {
            property QtObject fast: QtObject {
                property real pointerLag: 0
                property int strengthDuration: Math.round(90 * root.animMultiplier)
                property int exitDuration: Math.round(220 * root.animMultiplier)
            }
            property QtObject balanced: QtObject {
                property real pointerLag: 28
                property int strengthDuration: Math.round(150 * root.animMultiplier)
                property int exitDuration: Math.round(280 * root.animMultiplier)
            }
            property QtObject smooth: QtObject {
                property real pointerLag: 60
                property int strengthDuration: Math.round(220 * root.animMultiplier)
                property int exitDuration: Math.round(340 * root.animMultiplier)
            }
            property int hoverExitGrace: 90
        }

        property QtObject dockMagnification: QtObject {
            property int duration: Math.round(220 * root.animMultiplier)
            property int type: Easing.OutBack
            property real overshoot: 1.35
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.dockMagnification.duration
                    easing.type: root.animation.dockMagnification.type
                    easing.overshoot: root.animation.dockMagnification.overshoot
                }
            }
        }

        property QtObject scroll: QtObject {
            property int duration: Math.round(200 * root.animMultiplier)
            property int type: Easing.BezierSpline
            property list<real> bezierCurve: root.animationCurves.standardDecel
            property Component numberAnimation: Component {
                NumberAnimation {
                    duration: root.animation.scroll.duration
                    easing.type: root.animation.scroll.type
                    easing.bezierCurve: root.animation.scroll.bezierCurve
                }
            }
        }

        property QtObject menuDecel: QtObject {
            property int duration: Math.round(350 * root.animMultiplier)
            property int type: Easing.OutExpo
        }
    }

    sizes: QtObject {
        property real minimumTouchTarget: 48

        readonly property real familyWidgetGridStep: undefined ? 40 : 10

        property real widgetGridStep: {
            const configured = Config.options?.background?.widgets?.gridStep ?? 0;
            return configured > 0 ? configured : root.sizes.familyWidgetGridStep;
        }
        property real baseBarHeight: undefined
            ? Math.max(root.sizes.minimumTouchTarget, Config.options.bar.sizes.height)
            : Config.options.bar.sizes.height
        property real barHeight: BarInteraction.cornerStyle === 1 ? (baseBarHeight + root.sizes.hyprlandGapsOut * 2) : baseBarHeight
        readonly property real barReferenceHeight: 40
        readonly property real barReferenceWidth: 44
        readonly property real barContentScale: root.sizes.baseBarHeight / root.sizes.barReferenceHeight
        readonly property real verticalBarContentScale: root.sizes.verticalBarWidth / root.sizes.barReferenceWidth

        property real barCenterSideModuleWidth: Config.options?.bar.verbose ? 360 : 140
        property real barCenterSideModuleWidthShortened: 280
        property real barCenterSideModuleWidthHellaShortened: 190
        property real barShortenScreenWidthThreshold: 1200
        property real barHellaShortenScreenWidthThreshold: 1000
        property real elevationMargin: 10
        property real toolbarHeight: 46
        property real editModeToolbarHeight: 60
        property real editModeMargin: 24
        property real editModeEdgeMargin: 12
        property real editModeDrawerWidth: 380
        property real fabShadowRadius: 5
        property real fabHoveredShadowRadius: 7
        property real hyprlandGapsOut: 5
        property real mediaControlsWidth: 440
        property real mediaControlsHeight: 160
        property real notificationPopupWidth: 410
        property real osdWidth: 200
        property real searchWidthCollapsed: 350
        property real searchWidth: 500
        property real sidebarWidth: 460
        property real sidebarWidthExtended: 750
        property real baseVerticalBarWidth: Config.options.bar.sizes.width
        property real verticalBarWidth: baseVerticalBarWidth
        property real verticalBarWindowWidth: BarInteraction.cornerStyle === 1 ? (baseVerticalBarWidth + root.sizes.hyprlandGapsOut * 2) : baseVerticalBarWidth
        property real wallpaperSelectorWidth: 1200
        property real wallpaperSelectorHeight: 690
        property real wallpaperSelectorSidebarWidth: 180
        property real wallpaperSelectorSidebarButtonHeight: 48
        property real wallpaperSelectorSidebarHorizontalPadding: 6
        property real wallpaperSelectorSidebarButtonSpacing: 3
        property real wallpaperSelectorSidebarGroupSpacing: 10
        property real wallpaperSelectorSearchWidth: 300
        property real wallpaperSelectorSortDialogWidth: 280
        property real wallpaperSelectorItemMargins: 8
        property real wallpaperSelectorItemPadding: 6
        property int dockButtonSize: Math.round((Config.options?.dock.height ?? 60) * 0.85)
    }

    syntaxHighlightingTheme: root.m3colors.darkmode ? "Monokai" : "ayu Light"
}
