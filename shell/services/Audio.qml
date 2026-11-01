pragma Singleton

import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import Eclipse.Services
import qs.i18n

Singleton {
    id: root

    property string previousSinkName: ""
    property string previousSourceName: ""

    property list<PwNode> sinks: []
    property list<PwNode> sources: []
    property list<PwNode> streams: []

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool muted: !!sink?.audio?.muted
    readonly property real volume: sink?.audio?.volume ?? 0

    readonly property bool sourceMuted: !!source?.audio?.muted
    readonly property real sourceVolume: source?.audio?.volume ?? 0

    readonly property alias cava: cava
    readonly property alias beatTracker: beatTracker

    function setVolume(newVolume: real): void {
        if (sink?.ready && sink?.audio) {
            sink.audio.muted = false;
            sink.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
        }
    }

    function incrementVolume(amount: real): void {
        setVolume(volume + (amount || GlobalConfig.services.audioIncrement));
    }

    function decrementVolume(amount: real): void {
        setVolume(volume - (amount || GlobalConfig.services.audioIncrement));
    }

    function setSourceVolume(newVolume: real): void {
        if (source?.ready && source?.audio) {
            source.audio.muted = false;
            source.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
        }
    }

    function incrementSourceVolume(amount: real): void {
        setSourceVolume(sourceVolume + (amount || GlobalConfig.services.audioIncrement));
    }

    function decrementSourceVolume(amount: real): void {
        setSourceVolume(sourceVolume - (amount || GlobalConfig.services.audioIncrement));
    }

    function setAudioSink(newSink: PwNode): void {
        Pipewire.preferredDefaultAudioSink = newSink;
    }

    function setAudioSource(newSource: PwNode): void {
        Pipewire.preferredDefaultAudioSource = newSource;
    }

    function cycleNextAudioOutput(): void {
        if (sinks.length === 0)
            return;

        const currentIndex = sinks.findIndex(s => s === sink);
        const nextIndex = (currentIndex + 1) % sinks.length;
        setAudioSink(sinks[nextIndex]);
    }

    function setStreamVolume(stream: PwNode, newVolume: real): void {
        if (stream?.ready && stream?.audio) {
            stream.audio.muted = false;
            stream.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume));
            // Spotify ignora volume mudado de fora e reaplica o dele a cada música:
            // muda o volume interno do app (MPRIS) junto
            const player = mprisPlayerFor(stream);
            if (player)
                player.volume = Math.max(0, Math.min(1, newVolume));
        }
    }

    function mprisPlayerFor(stream: PwNode): var {
        const name = String(stream?.properties["application.name"] ?? "").toLowerCase();
        const binary = String(stream?.properties["application.process.binary"] ?? "").toLowerCase();
        if (!name && !binary)
            return null;
        return Players.list.find(p => {
            if (!Players.supportsAppVolume(p) || !p.volumeSupported || !p.canControl)
                return false;
            const id = Players.getIdentity(p).toLowerCase();
            const entry = String(p.desktopEntry ?? "").toLowerCase();
            return id === name || (entry && (entry === name || entry === binary));
        }) ?? null;
    }

    function setStreamMuted(stream: PwNode, muted: bool): void {
        if (stream?.ready && stream?.audio) {
            stream.audio.muted = muted;
        }
    }

    function getStreamVolume(stream: PwNode): real {
        return stream?.audio?.volume ?? 0;
    }

    function getStreamMuted(stream: PwNode): bool {
        return !!stream?.audio?.muted;
    }

    function getStreamName(stream: PwNode): string {
        if (!stream)
            return Tr.trCtx("Desconhecido", "unknown audio stream");
        // Try application name first, then description, then name
        return stream.properties["application.name"] || stream.description || stream.name || Tr.trCtx("App desconhecido", "unknown application audio stream");
    }

    // ---- Tema de sons (ShellExtras.soundTheme) ----
    // Evento do tema -> arquivo; vazio = usa os sons embutidos (SoundEffect)
    readonly property string soundsScript: `${Quickshell.shellDir}/assets/scripts/sons.py`
    readonly property string soundTheme: ShellExtras.soundTheme
    property var themeSounds: ({})

    onSoundThemeChanged: reloadSoundTheme()

    function reloadSoundTheme(): void {
        if (!soundTheme) {
            themeSounds = {};
            return;
        }
        // comando montado aqui: a binding do command pode ainda ter o tema antigo
        // quando este handler roda
        themeResolver.running = false;
        themeResolver.command = ["python3", soundsScript, "resolver", soundTheme];
        themeResolver.running = true;
    }

    // Toca o arquivo do tema com o pw-play (o SoundEffect só abre WAV)
    function playFile(path: string, vol: real): void {
        Quickshell.execDetached(["pw-play", "--volume", String(Math.max(0, vol)), path]);
    }

    // Prévia de um evento de um tema qualquer (Nexus), sem olhar os toggles
    function previewSound(event: string): void {
        const p = themeSounds[event];
        if (p)
            playFile(p, GlobalConfig.audio.sounds.sfxVolume);
    }

    function playSound(sfx: SoundEffect, setting: bool, event: string): void {
        if (!GlobalConfig.audio.sounds.enabled || !setting)
            return;
        const p = event ? themeSounds[event] : "";
        if (p)
            playFile(p, GlobalConfig.audio.sounds.sfxVolume);
        else
            sfx.play();
    }

    function playNotification(): void {
        if (!GlobalConfig.audio.sounds.enabled || !ShellExtras.notifSound)
            return;
        const p = themeSounds["message-new-instant"];
        if (p)
            playFile(p, GlobalConfig.audio.sounds.notificationVolume);
        else
            notificationSound.play();
    }

    function playCameraClick(): void {
        playSound(sfxCameraClick, GlobalConfig.audio.sounds.cameraClick, "screen-capture");
    }

    function playChargingStarted(): void {
        playSound(sfxChargingStarted, GlobalConfig.audio.sounds.chargingStarted, "power-plug");
    }

    function playEffectTick(): void {
        playSound(sfxEffectTick, GlobalConfig.audio.sounds.effectTick, "audio-volume-change");
    }

    function playLock(): void {
        playSound(sfxLock, GlobalConfig.audio.sounds.lock, "desktop-screen-lock");
    }

    function playUnlock(): void {
        playSound(sfxUnlock, GlobalConfig.audio.sounds.unlock, "desktop-login");
    }

    // Sons do primeiro boot (independem dos toggles de som do eclipse)
    function playStartup(): void {
        if (ShellExtras.introSound)
            sfxStartup.play();
    }

    function playBootUnlock(): void {
        if (ShellExtras.introSound)
            sfxBootUnlock.play();
    }

    function playLowBattery(): void {
        playSound(sfxLowBattery, GlobalConfig.audio.sounds.lowBattery, "battery-low");
    }

    function playVideoRecord(): void {
        playSound(sfxVideoRecord, GlobalConfig.audio.sounds.screenRecord, "screen-record-start");
    }

    function playVideoStop(): void {
        playSound(sfxVideoStop, GlobalConfig.audio.sounds.screenRecord, "screen-record-stop");
    }

    function refreshNodes(): void {
        const newSinks = [];
        const newSources = [];
        const newStreams = [];

        for (const node of Pipewire.nodes.values) {
            if (!node.isStream) {
                if (node.isSink)
                    newSinks.push(node);
                else if (node.audio)
                    newSources.push(node);
            } else if (node.audio) {
                newStreams.push(node);
            }
        }

        root.sinks = newSinks;
        root.sources = newSources;
        root.streams = newStreams;
    }

    onSinkChanged: {
        if (!sink?.ready)
            return;

        const newSinkName = sink.description || sink.name || Tr.trCtx("Dispositivo desconhecido", "unknown audio device");

        if (previousSinkName && previousSinkName !== newSinkName && GlobalConfig.utilities.toasts.audioOutputChanged)
            Toaster.toast(Tr.tr("Saída de áudio alterada"), Tr.tr("Usando agora: %1").arg(newSinkName), "volume_up");

        previousSinkName = newSinkName;
    }

    onSourceChanged: {
        if (!source?.ready)
            return;

        const newSourceName = source.description || source.name || Tr.trCtx("Dispositivo desconhecido", "unknown audio device");

        if (previousSourceName && previousSourceName !== newSourceName && GlobalConfig.utilities.toasts.audioInputChanged)
            Toaster.toast(Tr.tr("Entrada de áudio alterada"), Tr.tr("Usando agora: %1").arg(newSourceName), "mic");

        previousSourceName = newSourceName;
    }

    // Populate immediately: Pipewire.nodes may already be filled by the time this
    // lazily-loaded singleton is created, so onValuesChanged would never fire.
    Component.onCompleted: {
        refreshNodes();
        reloadSoundTheme();
        previousSinkName = sink?.description || sink?.name || Tr.trCtx("Dispositivo desconhecido", "unknown audio device");
        previousSourceName = source?.description || source?.name || Tr.trCtx("Dispositivo desconhecido", "unknown audio device");
    }

    Connections {
        function onValuesChanged(): void {
            root.refreshNodes();
        }

        target: Pipewire.nodes
    }

    // Always track the current defaults so volume/mute bind even if the lists
    // momentarily lag behind the default node.
    PwObjectTracker {
        objects: [root.sink, root.source, ...root.sinks, ...root.sources, ...root.streams].filter(n => n)
    }

    Process {
        id: themeResolver

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.themeSounds = root.soundTheme ? JSON.parse(text) : {};
                } catch (e) {
                    root.themeSounds = {};
                }
            }
        }
    }

    CavaProvider {
        id: cava

        bars: GlobalConfig.services.visualiserBars
    }

    BeatTracker {
        id: beatTracker
    }

    IpcHandler {
        function cycleOutput(): void {
            root.cycleNextAudioOutput();
        }

        // tema de sons: "tema N" (N = eventos encontrados) e prévia de um evento
        function soundTheme(): string {
            return `${root.soundTheme || "-"} ${Object.keys(root.themeSounds).length}`;
        }

        function preview(event: string): void {
            root.previewSound(event);
        }

        target: "audio"
    }

    SoundEffect {
        id: sfxCameraClick

        source: Qt.resolvedUrl("../assets/sounds/camera_click.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxChargingStarted

        source: Qt.resolvedUrl("../assets/sounds/ChargingStarted.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxEffectTick

        source: Qt.resolvedUrl("../assets/sounds/Effect_Tick.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxLock

        source: Qt.resolvedUrl(ShellExtras.modernSounds ? "../assets/sounds/modern/Lock.wav" : "../assets/sounds/Lock.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxUnlock

        source: Qt.resolvedUrl(ShellExtras.modernSounds ? "../assets/sounds/modern/Unlock.wav" : "../assets/sounds/Unlock.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxStartup

        source: Qt.resolvedUrl("../assets/sounds/modern/Startup.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume * 0.5
    }

    SoundEffect {
        id: sfxBootUnlock

        source: Qt.resolvedUrl("../assets/sounds/modern/BootUnlock.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume * 0.5
    }

    SoundEffect {
        id: sfxLowBattery

        source: Qt.resolvedUrl("../assets/sounds/LowBattery.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxVideoRecord

        source: Qt.resolvedUrl("../assets/sounds/VideoRecord.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: sfxVideoStop

        source: Qt.resolvedUrl("../assets/sounds/VideoStop.wav")
        volume: GlobalConfig.audio.sounds.sfxVolume
    }

    SoundEffect {
        id: notificationSound

        source: Qt.resolvedUrl("../assets/sounds/notifications/" + GlobalConfig.audio.sounds.notificationSound)
        volume: GlobalConfig.audio.sounds.notificationVolume
    }
}
