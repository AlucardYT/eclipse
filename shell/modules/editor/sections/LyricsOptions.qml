pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.services
import qs.modules.nexus.common
import qs.i18n

ColumnLayout {
    id: root

    readonly property var cfg: GlobalConfig.background.desktopLyrics
    readonly property var opts: cfg.options || ({})
    readonly property var readyProviders: (Lyrics.providerStates ?? []).filter(p => p.status === "ready")
    readonly property int lineCount: {
        const n = Number(opts.lineCount);
        return n === 1 || n === 3 || n === 5 ? n : (cfg.style === "minimal" ? 1 : 3);
    }
    readonly property var position: String(cfg.position || "bottom-center").split("-")

    function set(key: string, value: var): void {
        cfg[key] = value;
        GlobalConfig.save();
    }
    function setOpt(key: string, value: var): void {
        const next = Object.assign({}, opts);
        if (value === undefined)
            delete next[key];
        else
            next[key] = value;
        cfg.options = next;
        GlobalConfig.save();
    }
    function syncLabel(p: var): string {
        return p.syncType === "word" ? Tr.trCtx("%1 · word", "lyrics sync").arg(p.label) : Tr.trCtx("%1 · line", "lyrics sync").arg(p.label);
    }

    spacing: Tokens.spacing.extraSmall / 2

    ChipRow {
        first: true
        label: Tr.trCtx("Style", "lyrics")
        values: ["apple", "neon", "editorial", "minimal"]
        labels: [Tr.trCtx("Soft", "lyrics style"), Tr.trCtx("Neon", "lyrics style"), Tr.trCtx("Editorial", "lyrics style"), Tr.trCtx("Minimal", "lyrics style")]
        current: root.cfg.style || "apple"
        onPicked: v => root.set("style", v)
    }

    ChipRow {
        label: Tr.tr("Lines")
        values: ["1", "3", "5"]
        labels: ["1", "3", "5"]
        current: String(root.lineCount)
        onPicked: v => root.setOpt("lineCount", Number(v))
    }

    ChipRow {
        label: Tr.trCtx("Color", "lyrics")
        values: ["", "primary", "secondary", "tertiary", "onSurface"]
        labels: [Tr.trCtx("Auto", "lyrics color"), Tr.tr("Primary"), Tr.tr("Secondary"), Tr.tr("Tertiary"), Tr.trCtx("Text", "lyrics color")]
        current: String(root.opts.activeColor ?? "")
        onPicked: v => root.setOpt("activeColor", v || undefined)
    }

    SliderRow {
        label: Tr.tr("Glow")
        valueLabel: Math.round(value * 100) + "%"
        value: root.opts.glowStrength ?? ({
                neon: 0.85,
                minimal: 0.15,
                editorial: 0
            }[root.cfg.style] ?? 0.4)
        onReleased: v => root.setOpt("glowStrength", Math.round(v * 100) / 100)
    }

    ChipRow {
        label: Tr.trCtx("Font", "lyrics")
        values: ["body", "display", "clock", "mono"]
        labels: [Tr.trCtx("Text", "lyrics font"), Tr.trCtx("Display", "lyrics font"), Tr.trCtx("Clock", "lyrics font"), Tr.trCtx("Mono", "lyrics font")]
        current: String(root.opts.fontFamily ?? "body")
        onPicked: v => root.setOpt("fontFamily", v)
    }

    ChipRow {
        last: true
        label: Tr.trCtx("Weight", "font")
        values: ["regular", "medium", "demibold", "bold", "black"]
        labels: [Tr.trCtx("Regular", "font weight"), Tr.trCtx("Medium", "font weight"), Tr.trCtx("Semibold", "font weight"), Tr.trCtx("Bold", "font weight"), Tr.trCtx("Black", "font weight")]
        current: String(root.opts.fontWeight ?? "bold")
        onPicked: v => root.setOpt("fontWeight", v)
    }

    SectionHeader {
        text: Tr.trCtx("Placement", "lyrics")
    }

    ChipRow {
        first: true
        label: Tr.trCtx("Vertical", "position")
        values: ["top", "middle", "bottom"]
        labels: [Tr.trCtx("Top", "position"), Tr.trCtx("Middle", "position"), Tr.trCtx("Bottom", "position")]
        current: root.position[0] ?? "bottom"
        onPicked: v => root.set("position", `${v}-${root.position[1] ?? "center"}`)
    }

    ChipRow {
        label: Tr.trCtx("Horizontal", "position")
        values: ["left", "center", "right"]
        labels: [Tr.trCtx("Left", "position"), Tr.trCtx("Center", "position"), Tr.trCtx("Right", "position")]
        current: root.position[1] ?? "center"
        onPicked: v => root.set("position", `${root.position[0] ?? "bottom"}-${v}`)
    }

    ChipRow {
        label: Tr.trCtx("Text alignment", "lyrics")
        values: ["0", "1", "2"]
        labels: [Tr.trCtx("Left", "position"), Tr.trCtx("Center", "position"), Tr.trCtx("Right", "position")]
        current: String(root.cfg.alignment)
        onPicked: v => root.set("alignment", Number(v))
    }

    SliderRow {
        label: Tr.trCtx("Size", "lyrics")
        valueLabel: Math.round(root.cfg.scale * 100) + "%"
        value: (root.cfg.scale - 0.5) / 1.5
        onReleased: v => root.set("scale", Math.round((0.5 + v * 1.5) * 20) / 20)
    }

    SliderRow {
        last: true
        label: Tr.trCtx("Width", "lyrics")
        valueLabel: `${root.cfg.width} px`
        value: (root.cfg.width - 260) / 640
        onReleased: v => root.set("width", Math.round((260 + v * 640) / 10) * 10)
    }

    SectionHeader {
        text: Tr.trCtx("Content", "lyrics")
    }

    ChipRow {
        first: true
        label: Tr.tr("Under each line")
        values: ["auto", "translation", "romanization", "off"]
        labels: [Tr.trCtx("Auto", "lyrics subtitle"), Tr.tr("Translation"), Tr.tr("Romanization"), Tr.trCtx("Nothing", "lyrics subtitle")]
        current: String(root.opts.secondaryTextMode ?? "auto")
        onPicked: v => root.setOpt("secondaryTextMode", v)
    }

    ToggleRow {
        text: Tr.tr("Lift the sung word")
        checked: root.opts.wordLift ?? true
        onToggled: root.setOpt("wordLift", checked)
    }

    ToggleRow {
        text: Tr.tr("Blur distant lines")
        checked: root.opts.depthBlur ?? true
        onToggled: root.setOpt("depthBlur", checked)
    }

    ToggleRow {
        text: Tr.tr("Fade the edges")
        checked: root.opts.fadeEdges ?? true
        onToggled: root.setOpt("fadeEdges", checked)
    }

    ToggleRow {
        text: Tr.tr("Dots during instrumentals")
        checked: root.opts.showInstrumentalDots ?? true
        onToggled: root.setOpt("showInstrumentalDots", checked)
    }

    ToggleRow {
        text: Tr.tr("Backing vocals")
        checked: root.opts.showBackingVocals ?? true
        onToggled: root.setOpt("showBackingVocals", checked)
    }

    ToggleRow {
        text: Tr.tr("Duets on opposite sides")
        checked: root.opts.duetOppositeAlign ?? true
        onToggled: root.setOpt("duetOppositeAlign", checked)
    }

    ToggleRow {
        last: true
        text: Tr.tr("Sweep line-synced lyrics")
        subtext: Tr.tr("For sources without word timing")
        checked: root.opts.lineSyncedSweep ?? true
        onToggled: root.setOpt("lineSyncedSweep", checked)
    }

    SectionHeader {
        text: Tr.tr("This song")
    }

    ChipRow {
        first: true
        last: !Lyrics.hasLyrics
        label: Lyrics.trackTitle ? Tr.tr("Source for “%1”").arg(Lyrics.trackTitle) : Tr.tr("Nothing playing")
        values: ["auto", ...root.readyProviders.map(p => String(p.backend))]
        labels: [Tr.trCtx("Auto", "lyrics source"), ...root.readyProviders.map(p => root.syncLabel(p))]
        current: Lyrics.manualSource ? String(Lyrics.backend) : "auto"
        onPicked: v => Lyrics.selectProvider(v === "auto" ? LyricsBackend.Auto : Number(v))
    }

    StepperRow {
        last: true
        visible: Lyrics.hasLyrics
        label: Tr.tr("Timing")
        subtext: Tr.tr("Seconds the lyrics are shifted")
        from: -10
        to: 10
        stepSize: 0.1
        value: Math.round(Lyrics.offset * 10) / 10
        onMoved: v => Lyrics.offset = Math.round(v * 10) / 10
    }
}
