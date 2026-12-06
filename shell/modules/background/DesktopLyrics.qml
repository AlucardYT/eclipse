// Karaokê de letras no desktop.
// Baseado em modules/background/DesktopLyrics.qml de vacuited/shell (https://github.com/vacuited/shell) @ e5265642,
// licença GPL-3.0. Adaptado para o Eclipse: sem o popover/WidgetSurface do vacuited (a edição fica no modo
// editor do Eclipse), fundo e desfoque com os componentes do Eclipse, prévia em PT dentro do editor.

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.i18n
import "lyrics"

Item {
    id: root

    required property ShellScreen screen
    required property Item wallpaper
    required property real absX
    required property real absY

    // Modo editor aberto nesta tela: mostra a letra mesmo com janelas e, sem música, uma prévia.
    readonly property bool editing: Editor.ativo && Editor.monitor === (screen?.name ?? "")

    property real lyricsScale: Config.background.desktopLyrics.scale
    readonly property string stylePreset: String(Config.background.desktopLyrics.style || "apple")
    readonly property var lyricsOptions: Config.background.desktopLyrics.options || ({})

    readonly property bool weActive: wallpaper?.weSurfaceActive ?? wallpaper?.weSurfaceVisible ?? false
    readonly property bool bgEnabled: Config.background.desktopLyrics.background.enabled
    readonly property bool blurEnabled: bgEnabled && Config.background.desktopLyrics.background.blur && !GameMode.enabled
    readonly property bool invertColors: Config.background.desktopLyrics.invertColors
    readonly property bool useLightSet: Colours.light ? !invertColors : invertColors
    readonly property int alignment: Config.background.desktopLyrics.alignment
    readonly property bool autoHideFullscreen: Config.background.desktopLyrics.autoHideFullscreen
    readonly property bool autoHideTiled: Config.background.desktopLyrics.autoHideTiled

    readonly property bool hasFullscreen: Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.some(t => t.lastIpcObject?.fullscreen !== 0) ?? false
    readonly property bool hasTiled: Hypr.monitorFor(screen)?.activeWorkspace?.toplevels?.values.some(t => !t.lastIpcObject?.floating && t.lastIpcObject?.fullscreen === 0) ?? false
    readonly property bool shouldHide: !editing && ((autoHideFullscreen && hasFullscreen) || (autoHideTiled && hasTiled))

    // --- Opções (mapa livre `options`, mesmas chaves do vacuited) ---
    readonly property int effectiveLineCount: {
        const raw = Number(lyricsOptions?.lineCount);
        if (raw === 1 || raw === 3 || raw === 5)
            return raw;
        return stylePreset === "minimal" ? 1 : 3;
    }

    readonly property string resolvedFontFamily: {
        const opt = String(lyricsOptions?.fontFamily ?? "body").trim();
        if (opt === "" || opt === "body")
            return GlobalConfig.appearance.font.body.family || "Sans Serif";
        if (opt === "display")
            return GlobalConfig.appearance.font.headline.family || "Sans Serif";
        if (opt === "clock")
            return GlobalConfig.appearance.font.clock || "Rubik";
        if (opt === "mono")
            return GlobalConfig.appearance.font.mono.family || "monospace";
        return opt;
    }

    readonly property int resolvedFontWeight: {
        switch (String(lyricsOptions?.fontWeight ?? "bold").toLowerCase()) {
        case "regular":
            return Font.Normal;
        case "medium":
            return Font.Medium;
        case "demibold":
            return Font.DemiBold;
        case "black":
            return Font.Black;
        default:
            return Font.Bold;
        }
    }

    readonly property bool wordLift: Boolean(lyricsOptions?.wordLift ?? true)
    readonly property bool depthBlur: Boolean(lyricsOptions?.depthBlur ?? true)
    readonly property bool fadeEdges: Boolean(lyricsOptions?.fadeEdges ?? true)
    readonly property bool showInstrumentalDots: Boolean(lyricsOptions?.showInstrumentalDots ?? true)
    readonly property bool showBackingVocals: Boolean(lyricsOptions?.showBackingVocals ?? true)
    readonly property bool duetOppositeAlign: Boolean(lyricsOptions?.duetOppositeAlign ?? true)
    readonly property string secondaryTextMode: String(lyricsOptions?.secondaryTextMode ?? "auto")
    // Letra só por linha (ex.: LRCLIB) ganha uma varredura pela linha inteira. No Eclipse vem ligado.
    readonly property bool lineSyncedSweep: Boolean(lyricsOptions?.lineSyncedSweep ?? true)
    readonly property string verticalAnchor: {
        const raw = String(lyricsOptions?.verticalAnchor ?? "center").toLowerCase();
        return (raw === "top" || raw === "bottom") ? raw : "center";
    }
    readonly property real focusAnchorRatio: {
        if (effectiveLineCount === 1)
            return 0.5;
        if (verticalAnchor === "top")
            return 0.28;
        if (verticalAnchor === "bottom")
            return 0.72;
        return 0.5;
    }

    readonly property real glowStrength: {
        if (lyricsOptions?.glowStrength !== undefined && lyricsOptions.glowStrength !== null)
            return Math.max(0.0, Math.min(1.0, Number(lyricsOptions.glowStrength)));
        switch (stylePreset) {
        case "neon":
            return 0.85;
        case "minimal":
            return 0.15;
        case "editorial":
            return 0.0;
        default:
            return 0.40;
        }
    }

    // --- Cores ---
    readonly property color safePrimary: useLightSet ? Colours.palette.m3primaryContainer : Colours.palette.m3primary
    readonly property color safeSecondary: useLightSet ? Colours.palette.m3secondaryContainer : Colours.palette.m3secondary
    readonly property color safeTertiary: useLightSet ? Colours.palette.m3tertiaryContainer : Colours.palette.m3tertiary
    readonly property color safeOnSurface: invertColors ? Colours.palette.m3inverseOnSurface : Colours.palette.m3onSurface

    readonly property bool hasCustomActiveColor: String(lyricsOptions?.activeColor ?? "") !== ""
    readonly property color autoActiveColor: (stylePreset === "minimal" || stylePreset === "editorial") ? safeOnSurface : safePrimary
    readonly property color resolvedActiveColor: resolveRoleColor(String(lyricsOptions?.activeColor ?? ""), autoActiveColor)

    readonly property color autoUnsungColor: {
        if (hasCustomActiveColor)
            return Qt.alpha(resolvedActiveColor, stylePreset === "neon" ? 0.44 : 0.40);
        if (stylePreset === "neon")
            return Qt.alpha(safeTertiary, 0.48);
        if (stylePreset === "editorial")
            return Qt.alpha(safeSecondary, 0.48);
        if (stylePreset === "minimal")
            return Qt.alpha(safeOnSurface, 0.40);
        return Qt.alpha(safeOnSurface, 0.45);
    }
    readonly property color autoInactiveColor: {
        if (hasCustomActiveColor)
            return Qt.alpha(resolvedActiveColor, stylePreset === "editorial" ? 0.54 : 0.64);
        if (stylePreset === "editorial")
            return Qt.alpha(safeSecondary, 0.62);
        if (stylePreset === "minimal")
            return Qt.alpha(safeSecondary, 0.66);
        if (stylePreset === "neon")
            return Qt.alpha(safeSecondary, 0.72);
        return Qt.alpha(safeSecondary, 0.76);
    }

    readonly property color resolvedUnsungColor: resolveRoleColor(String(lyricsOptions?.unsungColor ?? ""), autoUnsungColor)
    readonly property color resolvedInactiveColor: resolveRoleColor(String(lyricsOptions?.inactiveColor ?? ""), autoInactiveColor)
    readonly property color resolvedGlowColor: (stylePreset === "minimal" || stylePreset === "editorial") ? safePrimary : resolvedActiveColor

    readonly property real activePointSize: {
        if (stylePreset === "minimal")
            return Tokens.font.title.medium.pointSize * 1.15 * lyricsScale;
        if (stylePreset === "editorial")
            return Tokens.font.headline.small.pointSize * 1.04 * lyricsScale;
        if (stylePreset === "neon")
            return Tokens.font.title.medium.pointSize * 1.32 * lyricsScale;
        return Tokens.font.title.medium.pointSize * 1.28 * lyricsScale;
    }

    readonly property real inactivePointSize: {
        if (stylePreset === "minimal")
            return Tokens.font.body.medium.pointSize * 0.95 * lyricsScale;
        if (stylePreset === "editorial")
            return Tokens.font.body.medium.pointSize * 0.92 * lyricsScale;
        if (stylePreset === "neon")
            return Tokens.font.body.large.pointSize * 0.98 * lyricsScale;
        return Tokens.font.body.large.pointSize * lyricsScale;
    }

    // --- Tempo: posição suavizada a cada quadro, corrigida pelo MPRIS ---
    property real smoothPosition: 0
    property real previewPosition: 0
    property int _lastScrolledIndex: 0
    property bool _needsSnapScroll: true
    property real _lastRawMprisPos: -1
    property string _lastTrackKey: ""
    property bool _pollingPosition: false

    readonly property real playbackRate: (typeof Players.active?.rate === "number" && isFinite(Players.active.rate)) ? Players.active.rate : 1.0
    readonly property bool showingPreview: editing && !Lyrics.hasLyrics && !Lyrics.loading
    readonly property bool shouldDisplay: (hasDisplayContent || Lyrics.loading) && !shouldHide
    readonly property real effectiveTime: showingPreview ? previewPosition : (smoothPosition - Lyrics.offset)

    // Prévia mostrada no modo editor quando nada está tocando.
    readonly property var sampleRichLines: [
        makeSampleLine(0.0, 3.3, ["A", "letra", "acende", "palavra", "por", "palavra"], false, ""),
        makeSampleLine(3.3, 6.7, ["no", "ritmo", "da", "música", "que", "toca"], false, "(segunda voz)"),
        makeSampleLine(6.7, 9.95, ["e", "segue", "a", "voz", "até", "o", "fim"], true, "")
    ]

    readonly property var sourceLines: showingPreview ? sampleRichLines : (Lyrics.hasLyrics ? Lyrics.richLines : [])
    readonly property var displayLines: buildDisplayLines(sourceLines, showInstrumentalDots)
    readonly property bool hasDisplayContent: displayLines.length > 0
    readonly property int activeDisplayIndex: findIndexForTime(displayLines, effectiveTime)

    readonly property int padH: Math.round((bgEnabled ? 28 : 26) * lyricsScale)
    readonly property int padV: Math.round((bgEnabled ? 16 : 12) * lyricsScale)

    function makeSampleLine(start: real, end: real, words: var, opposite: bool, bg: string): var {
        const step = (end - start - 0.4) / words.length;
        const groups = words.map((w, i) => {
            const s = start + 0.15 + i * step;
            return {
                text: w,
                start: s,
                end: s + step,
                trailingSpace: i < words.length - 1,
                syllables: [{ text: w, start: s, end: s + step }]
            };
        });
        return {
            time: start,
            endTime: end,
            text: words.join(" "),
            isWordSynced: true,
            oppositeTurn: opposite,
            bgText: bg,
            bgGroups: [],
            translation: "",
            romanization: "",
            agent: opposite ? "v2" : "v1",
            groups: groups
        };
    }

    function resolveRoleColor(key: string, fallback: color): color {
        switch (key) {
        case "primary":
            return Colours.palette.m3primary;
        case "secondary":
            return Colours.palette.m3secondary;
        case "tertiary":
            return Colours.palette.m3tertiary;
        case "onSurface":
            return Colours.palette.m3onSurface;
        case "inverseSurface":
            return Colours.palette.m3inverseSurface;
        case "primaryContainer":
            return Colours.palette.m3primaryContainer;
        case "secondaryContainer":
            return Colours.palette.m3secondaryContainer;
        case "tertiaryContainer":
            return Colours.palette.m3tertiaryContainer;
        default:
            return fallback;
        }
    }

    function instrumental(start: real, end: real): var {
        return {
            isInstrumental: true,
            time: start,
            endTime: end,
            text: "",
            bgText: "",
            groups: [],
            bgGroups: [],
            isWordSynced: false,
            translation: "",
            romanization: "",
            agent: "",
            oppositeTurn: false
        };
    }

    function lineStart(line: var): real {
        const isWord = Boolean(line?.isWordSynced) && (line?.groups?.length ?? 0) > 0;
        if (isWord && Number(line.groups[0]?.start) > 0)
            return Number(line.groups[0].start);
        return Number(line?.time ?? 0);
    }

    // Junta as linhas do serviço e põe os "pontinhos" nos trechos instrumentais longos.
    function buildDisplayLines(rich: var, includeDots: bool): var {
        const out = [];
        if (!rich || rich.length === 0)
            return out;

        const firstStart = lineStart(rich[0]);
        if (includeDots && firstStart >= 3.5)
            out.push(instrumental(0.0, Math.max(0.1, firstStart - 0.15)));

        let prevLineStart = -1;
        for (let i = 0; i < rich.length; i++) {
            const cur = rich[i];
            const nxt = i + 1 < rich.length ? rich[i + 1] : null;
            const curText = String(cur?.text ?? "").trim();
            const curBg = String(cur?.bgText ?? "").trim();
            const curTime = Number(cur?.time ?? 0);
            const curEnd = Number(cur?.endTime ?? curTime);
            const nxtStart = nxt ? lineStart(nxt) : 0;

            if (curText === "" && curBg === "") {
                if (includeDots && nxt) {
                    const gapEnd = Math.max(curTime + 0.1, nxtStart - 0.15);
                    if (gapEnd - curTime >= 3.35)
                        out.push(instrumental(curTime, gapEnd));
                }
                continue;
            }

            const isWord = Boolean(cur?.isWordSynced ?? false) && (cur?.groups?.length ?? 0) > 0;
            const firstWordStart = isWord ? Number(cur.groups[0]?.start ?? curTime) : curTime;
            const lastWordEnd = isWord ? Number(cur.groups[cur.groups.length - 1]?.end ?? curEnd) : curEnd;
            let effStart = (isWord && isFinite(firstWordStart) && firstWordStart > 0) ? firstWordStart : curTime;
            if (prevLineStart >= 0 && effStart < prevLineStart)
                effStart = prevLineStart;
            prevLineStart = effStart;
            // Linha sem fim conhecido (só por linha) vai até a próxima, para a varredura não acabar na hora.
            let effEnd = Math.max(curEnd, isFinite(lastWordEnd) ? lastWordEnd : curEnd);
            if (!isWord && nxt && effEnd <= effStart + 0.05)
                effEnd = Math.max(effStart + 0.5, nxtStart - 0.1);

            out.push({
                isInstrumental: false,
                time: effStart,
                endTime: effEnd,
                text: String(cur?.text ?? ""),
                bgText: String(cur?.bgText ?? ""),
                groups: cur?.groups ?? [],
                bgGroups: cur?.bgGroups ?? [],
                isWordSynced: Boolean(cur?.isWordSynced ?? false),
                translation: String(cur?.translation ?? ""),
                romanization: String(cur?.romanization ?? ""),
                agent: String(cur?.agent ?? ""),
                oppositeTurn: Boolean(cur?.oppositeTurn ?? false)
            });

            if (includeDots && nxt && effEnd > effStart && nxtStart > effEnd) {
                const gapStart = effEnd + 0.15;
                const gapEnd = nxtStart - 0.15;
                if (gapEnd - gapStart >= 3.5)
                    out.push(instrumental(gapStart, gapEnd));
            }
        }
        return out;
    }

    function findIndexForTime(lines: var, t: real): int {
        if (!lines || lines.length === 0)
            return -1;
        const target = t + 0.02;
        let lo = 0;
        let hi = lines.length;
        while (lo < hi) {
            const mid = (lo + hi) >> 1;
            if (Number(lines[mid].time ?? 0) <= target)
                lo = mid + 1;
            else
                hi = mid;
        }
        return lo - 1;
    }

    function reloadTrack(): void {
        const p = Players.active;
        if (p) {
            const trackKey = `${p.trackArtist ?? ""}\0${p.trackTitle ?? ""}`;
            const safeLen = (typeof p.length === "number" && isFinite(p.length) && p.length >= 5) ? p.length : 0;
            Lyrics.setTrack(p.trackArtist, p.trackTitle, p.trackAlbum, safeLen);
            const pos = Number(p.position ?? 0);
            if (isFinite(pos) && (trackKey !== root._lastTrackKey || Math.abs(pos - root.smoothPosition) > 1.2)) {
                root._lastRawMprisPos = -1;
                root.smoothPosition = pos;
            }
            root._lastTrackKey = trackKey;
        } else {
            Lyrics.clearTrack();
            root.smoothPosition = 0;
            root._lastRawMprisPos = -1;
            root._lastTrackKey = "";
        }
    }

    function syncFromPlayer(allowStaleSnap: bool): void {
        if (root.showingPreview)
            return;
        const p = Players.active;
        if (!p)
            return;
        const rawPos = Number(p.position ?? 0);
        if (!isFinite(rawPos))
            return;
        if (!p.isPlaying || GameMode.enabled) {
            root._lastRawMprisPos = rawPos;
            root.smoothPosition = rawPos;
            return;
        }
        const rawChanged = root._lastRawMprisPos < 0 || Math.abs(rawPos - root._lastRawMprisPos) > 0.005;
        const drift = rawPos - root.smoothPosition;
        if (!rawChanged && !allowStaleSnap) {
            // O player ainda não mandou posição nova: não puxa pra trás, a não ser que tenha travado de verdade.
            if (Math.abs(drift) > 2.0)
                root.smoothPosition = rawPos;
            return;
        }
        root._lastRawMprisPos = rawPos;
        if (Math.abs(drift) > 1.2)
            root.smoothPosition = rawPos;
        else if (drift < -0.15 && drift > -0.65)
            root.smoothPosition += drift * 0.12;
        else
            root.smoothPosition += drift * 0.25;
    }

    function computeTargetContentY(idx: int): real {
        if (!lyricsFlick || lineRepeater.count <= 0 || lyricsFlick.height <= 0 || lyricsFlick.contentHeight <= 0)
            return 0;
        const slot = lineRepeater.itemAt(Math.max(0, Math.min(lineRepeater.count - 1, idx)));
        if (!slot)
            return 0;
        const anchorPx = lyricsFlick.height * root.focusAnchorRatio;
        const rawY = slot.y + slot.height * 0.5 - anchorPx;
        const maxY = Math.max(0, lyricsFlick.contentHeight - lyricsFlick.height);
        return Math.max(0, Math.min(maxY, rawY));
    }

    function updateScrollPosition(): void {
        if (!lyricsFlick || lineRepeater.count <= 0 || lyricsFlick.height <= 0)
            return;

        const targetIdx = Math.max(0, Math.min(lineRepeater.count - 1, root.activeDisplayIndex));
        const desiredY = computeTargetContentY(targetIdx);
        const snapNow = GameMode.enabled || root._needsSnapScroll || Math.abs(targetIdx - root._lastScrolledIndex) > 4;

        if (snapNow) {
            scrollAnim.stop();
            lyricsFlick.contentY = desiredY;
            root._needsSnapScroll = false;
        } else if (Math.abs(lyricsFlick.contentY - desiredY) <= 0.5) {
            scrollAnim.stop();
            lyricsFlick.contentY = desiredY;
        } else if (!scrollAnim.running || Math.abs(scrollAnim.to - desiredY) > 0.5) {
            scrollAnim.stop();
            scrollAnim.from = lyricsFlick.contentY;
            scrollAnim.to = desiredY;
            scrollAnim.start();
        }
        root._lastScrolledIndex = targetIdx;
    }

    function relayout(): void {
        linesCol.forceLayout();
        root.updateScrollPosition();
    }

    function scheduleSnapScroll(): void {
        _needsSnapScroll = true;
        Qt.callLater(relayout);
    }

    onDisplayLinesChanged: scheduleSnapScroll()
    onStylePresetChanged: scheduleSnapScroll()
    onResolvedFontFamilyChanged: scheduleSnapScroll()
    onResolvedFontWeightChanged: scheduleSnapScroll()
    onLyricsScaleChanged: scheduleSnapScroll()
    onEffectiveLineCountChanged: scheduleSnapScroll()
    onFocusAnchorRatioChanged: Qt.callLater(relayout)

    onActiveDisplayIndexChanged: {
        if (lineRepeater.count > 0)
            root.updateScrollPosition();
    }

    onVisibleChanged: {
        if (visible && !showingPreview) {
            const p = Players.active;
            if (p) {
                root._pollingPosition = true;
                p.positionChanged();
                root._pollingPosition = false;
                root._lastRawMprisPos = -1;
                root.syncFromPlayer(true);
            }
            scheduleSnapScroll();
        }
    }

    Component.onCompleted: {
        root.reloadTrack();
        root.scheduleSnapScroll();
    }

    implicitWidth: Math.max(260, Math.round(Config.background.desktopLyrics.width * lyricsScale))
    implicitHeight: {
        if (effectiveLineCount === 1)
            return Math.max(Math.round(80 * lyricsScale), Math.round(lyricsFlick.activeItemH + padV * 2 + 20 * lyricsScale));
        if (effectiveLineCount >= 5)
            return Math.round(340 * lyricsScale);
        return Math.round(230 * lyricsScale);
    }
    width: implicitWidth
    height: implicitHeight

    opacity: root.shouldDisplay ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        Anim {}
    }

    Behavior on lyricsScale {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    Behavior on implicitHeight {
        Anim {
            type: Anim.DefaultSpatial
        }
    }

    NumberAnimation {
        id: scrollAnim

        target: lyricsFlick
        property: "contentY"
        duration: Tokens.anim.durations.expressiveDefaultSpatial
        easing: Tokens.anim.emphasizedDecel
    }

    FrameAnimation {
        running: root.visible && !root.shouldHide && !GameMode.enabled
            && (root.showingPreview || ((Players.active?.isPlaying ?? false) && Lyrics.hasLyrics))

        onTriggered: {
            const dt = Math.min(0.1, Math.max(0, frameTime));
            if (root.showingPreview) {
                root.previewPosition = (root.previewPosition + dt) % 10.0;
                return;
            }
            if (Players.active?.isPlaying)
                root.smoothPosition += dt * root.playbackRate;
        }
    }

    Timer {
        running: root.visible && !root.shouldHide && !root.showingPreview && Players.active !== null
        interval: Math.max(100, GlobalConfig.dashboard.mediaUpdateInterval)
        triggeredOnStart: true
        repeat: true

        onTriggered: {
            const p = Players.active;
            if (!p)
                return;
            root._pollingPosition = true;
            p.positionChanged();
            root._pollingPosition = false;
            root.syncFromPlayer(false);
        }
    }

    Connections {
        target: Players

        function onActiveChanged(): void {
            root.reloadTrack();
        }
    }

    Connections {
        ignoreUnknownSignals: true
        target: Players.active

        function onPostTrackChanged(): void {
            root.reloadTrack();
        }
        function onTrackTitleChanged(): void {
            root.reloadTrack();
        }
        function onTrackArtistChanged(): void {
            root.reloadTrack();
        }
        function onIsPlayingChanged(): void {
            const pos = Number(Players.active?.position ?? 0);
            if (isFinite(pos)) {
                root._lastRawMprisPos = -1;
                root.smoothPosition = pos;
            }
        }
        function onPositionChanged(): void {
            if (root.showingPreview || root._pollingPosition)
                return;
            root.syncFromPlayer(false);
        }
    }

    Connections {
        target: Lyrics

        function onLyricsChanged(): void {
            const pos = Number(Players.active?.position ?? 0);
            if (isFinite(pos)) {
                root._lastRawMprisPos = -1;
                root.smoothPosition = pos;
            }
            root.scheduleSnapScroll();
        }
        function onOffsetChanged(): void {
            root.scheduleSnapScroll();
        }
    }

    Item {
        id: lyricsContainer

        anchors.fill: parent

        // Fundo opcional, igual ao de antes no Eclipse: desfoque do papel de parede + placa da paleta.
        Loader {
            asynchronous: true
            anchors.fill: parent
            active: root.blurEnabled && root.wallpaper !== null

            sourceComponent: MultiEffect {
                source: ShaderEffectSource {
                    sourceItem: root.wallpaper
                    sourceRect: Qt.rect(root.absX, root.absY, root.width, root.height)
                }
                maskSource: backgroundPlate
                maskEnabled: true
                blurEnabled: true
                blur: 1
                blurMax: 64
                autoPaddingEnabled: false
            }
        }

        StyledRect {
            id: backgroundPlate

            visible: root.bgEnabled
            anchors.fill: parent
            radius: Tokens.rounding.large * root.lyricsScale
            opacity: Config.background.desktopLyrics.background.opacity
            color: Colours.palette.m3surface

            layer.enabled: root.blurEnabled
        }

        Loader {
            anchors.centerIn: parent
            asynchronous: true
            active: opacity > 0
            opacity: Lyrics.loading && !Lyrics.hasLyrics ? 1 : 0

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.large * root.lyricsScale

                StyledRect {
                    id: loadingCircle

                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: shape.implicitSize + Tokens.padding.medium * 2 * root.lyricsScale
                    implicitHeight: shape.implicitSize + Tokens.padding.medium * 2 * root.lyricsScale
                    color: Colours.palette.m3primaryContainer
                    radius: Tokens.rounding.full

                    LoadingIndicator {
                        id: shape

                        anchors.centerIn: loadingCircle
                        implicitSize: Math.round(Tokens.sizes.dashboard.mediaSectionWidth / 5 * root.lyricsScale)
                        containsIcon: true
                        color: Colours.palette.m3primary
                    }
                }

                StyledText {
                    text: Tr.tr("Loading lyrics…")
                    color: root.safeSecondary
                    font.pointSize: Tokens.font.title.medium.pointSize * root.lyricsScale
                    font.family: Tokens.font.title.medium.family
                    font.weight: Tokens.font.title.medium.weight
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }

        Item {
            id: fadeContainer

            anchors.fill: parent
            clip: true
            opacity: root.hasDisplayContent ? 1 : 0

            layer.enabled: root.fadeEdges && root.visible && !root.shouldHide && root.hasDisplayContent && !GameMode.enabled && width > 0 && height > 0
            layer.effect: Mask {
                maskSource: fadeMask
            }

            Behavior on opacity {
                Anim {
                    type: Anim.SlowEffects
                }
            }

            Rectangle {
                id: fadeMask

                layer.enabled: fadeContainer.layer.enabled
                visible: false
                width: fadeContainer.width
                height: fadeContainer.height

                gradient: Gradient {
                    orientation: Gradient.Vertical

                    GradientStop {
                        color: Qt.alpha("black", 0)
                        position: 0.0
                    }
                    GradientStop {
                        color: Qt.alpha("black", 1)
                        position: root.effectiveLineCount === 1 ? 0.14 : (root.verticalAnchor === "top" ? 0.08 : (root.effectiveLineCount >= 5 ? 0.15 : 0.20))
                    }
                    GradientStop {
                        color: Qt.alpha("black", 1)
                        position: root.effectiveLineCount === 1 ? 0.86 : (root.verticalAnchor === "bottom" ? 0.92 : (root.effectiveLineCount >= 5 ? 0.85 : 0.80))
                    }
                    GradientStop {
                        color: Qt.alpha("black", 0)
                        position: 1.0
                    }
                }
            }

            Flickable {
                id: lyricsFlick

                readonly property Item activeSlot: (root.activeDisplayIndex >= 0 && root.activeDisplayIndex < lineRepeater.count) ? lineRepeater.itemAt(root.activeDisplayIndex) : (lineRepeater.count > 0 ? lineRepeater.itemAt(0) : null)
                readonly property real activeItemH: activeSlot ? activeSlot.height : Math.round(38 * root.lyricsScale)

                anchors.fill: parent
                anchors.leftMargin: root.padH
                anchors.rightMargin: root.padH
                anchors.topMargin: root.padV
                anchors.bottomMargin: root.padV

                interactive: false
                clip: false
                contentWidth: width
                contentHeight: linesCol.height

                onWidthChanged: root.scheduleSnapScroll()
                onHeightChanged: {
                    if (root.effectiveLineCount === 1 && !root._needsSnapScroll)
                        Qt.callLater(root.relayout);
                    else
                        root.scheduleSnapScroll();
                }

                Column {
                    id: linesCol

                    width: lyricsFlick.width
                    spacing: Math.round((root.stylePreset === "editorial" ? 12 : 8) * root.lyricsScale)
                    onHeightChanged: Qt.callLater(root.updateScrollPosition)

                    Item {
                        width: linesCol.width
                        height: Math.max(0, Math.round(lyricsFlick.height * root.focusAnchorRatio))
                    }

                    Repeater {
                        id: lineRepeater

                        model: root.displayLines

                        delegate: Item {
                            id: lineSlot

                            required property var modelData
                            required property int index

                            readonly property bool isInst: Boolean(modelData?.isInstrumental ?? false)
                            readonly property int dist: index - root.activeDisplayIndex
                            readonly property int maxVisibleDist: root.effectiveLineCount >= 5 ? 2 : 1
                            readonly property bool inRenderWindow: Math.abs(dist) <= (root.effectiveLineCount >= 5 ? 5 : 4)
                            readonly property bool visibleInSlot: {
                                if (root.effectiveLineCount === 1)
                                    return index === Math.max(0, root.activeDisplayIndex);
                                if (!root.fadeEdges && Math.abs(dist) > maxVisibleDist)
                                    return false;
                                return true;
                            }

                            width: linesCol.width
                            implicitHeight: Math.max(1, isInst ? dotsLoader.implicitHeight : lineLoader.implicitHeight)
                            height: implicitHeight
                            opacity: visibleInSlot ? (root.effectiveLineCount === 1 && root.activeDisplayIndex < 0 ? 0.60 : 1.0) : 0.0

                            Behavior on opacity {
                                enabled: !GameMode.enabled

                                NumberAnimation {
                                    duration: Tokens.anim.durations.expressiveDefaultEffects
                                    easing: Tokens.anim.emphasizedDecel
                                }
                            }

                            Loader {
                                id: lineLoader

                                width: lineSlot.width
                                active: !lineSlot.isInst
                                visible: active && lineSlot.inRenderWindow

                                sourceComponent: KaraokeLine {
                                    width: lineSlot.width
                                    maxWidth: lineSlot.width
                                    lineData: lineSlot.modelData
                                    currentTime: root.effectiveTime
                                    distance: lineSlot.dist
                                    stylePreset: root.stylePreset
                                    alignment: root.alignment
                                    duetOppositeAlign: root.duetOppositeAlign
                                    fontFamily: root.resolvedFontFamily
                                    activePointSize: root.activePointSize
                                    inactivePointSize: root.inactivePointSize
                                    fontWeight: root.resolvedFontWeight
                                    activeColor: root.resolvedActiveColor
                                    unsungColor: root.resolvedUnsungColor
                                    inactiveColor: root.resolvedInactiveColor
                                    glowColor: root.resolvedGlowColor
                                    glowStrength: root.glowStrength
                                    wordLift: root.wordLift
                                    depthBlur: root.depthBlur
                                    showBackingVocals: root.showBackingVocals
                                    secondaryTextMode: root.secondaryTextMode
                                    lineSyncedSweep: root.lineSyncedSweep
                                    weActive: root.weActive
                                    lyricsScale: root.lyricsScale
                                    textShadowEnabled: !root.bgEnabled && Config.background.desktopLyrics.shadow.enabled
                                    textShadowOpacity: Config.background.desktopLyrics.shadow.opacity
                                    textShadowBlur: Math.max(0.0, Math.min(1.0, Config.background.desktopLyrics.shadow.blur / 2.0))
                                    inRenderWindow: lineSlot.inRenderWindow
                                }
                            }

                            Loader {
                                id: dotsLoader

                                width: lineSlot.width
                                active: lineSlot.isInst
                                visible: active && lineSlot.inRenderWindow

                                sourceComponent: InstrumentalDots {
                                    readonly property real gStart: Number(lineSlot.modelData?.time ?? 0)
                                    readonly property real gEnd: Number(lineSlot.modelData?.endTime ?? (gStart + 3.5))
                                    readonly property real gDur: Math.max(0.1, gEnd - gStart)

                                    width: lineSlot.width
                                    active: lineSlot.dist === 0
                                    progress: lineSlot.dist < 0 ? 1.0 : (lineSlot.dist > 0 ? 0.0 : Math.max(0.0, Math.min(1.0, (root.effectiveTime - gStart) / gDur)))
                                    alignment: root.alignment
                                    lyricsScale: root.lyricsScale
                                    activeColor: root.resolvedActiveColor
                                    unsungColor: root.resolvedUnsungColor
                                    glowColor: root.resolvedGlowColor
                                    glowStrength: root.glowStrength
                                    textShadowEnabled: !root.bgEnabled && Config.background.desktopLyrics.shadow.enabled
                                    textShadowOpacity: Config.background.desktopLyrics.shadow.opacity
                                    textShadowBlur: Math.max(0.0, Math.min(1.0, Config.background.desktopLyrics.shadow.blur / 2.0))
                                }
                            }
                        }
                    }

                    Item {
                        width: linesCol.width
                        height: Math.max(0, Math.round(lyricsFlick.height * (1.0 - root.focusAnchorRatio)))
                    }
                }
            }
        }
    }
}
