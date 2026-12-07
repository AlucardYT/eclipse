pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.Services
import qs.components.rows
import qs.components
import qs.services
import qs.i18n

ColumnLayout {
    id: root

    readonly property var readyProviders: (Lyrics.providerStates ?? []).filter(p => p.status === "ready")

    function syncLabel(p: var): string {
        return p.syncType === "word" ? Tr.trCtx("%1 · word", "lyrics sync").arg(p.label) : Tr.trCtx("%1 · line", "lyrics sync").arg(p.label);
    }

    spacing: Tokens.spacing.extraSmall / 2

    SectionHeader {
        first: true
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
