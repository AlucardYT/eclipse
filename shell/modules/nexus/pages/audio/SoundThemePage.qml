pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Nexus › Áudio › Tema de sons: escolhe o tema (freedesktop) usado pelo Eclipse e pelos
// apps GTK, e edita/gera o tema "calmo" (assets/scripts/sons.py)
PageBase {
    id: root

    title: Tr.tr("Sound theme")
    isSubPage: true

    property var themes: []
    property bool generating: false
    readonly property var gen: ShellExtras.soundGen ?? ({})
    readonly property list<string> styles: ["gota", "feltro", "brisa"]
    readonly property list<MenuItem> styleItems: [
        MenuItem { text: Tr.trCtx("Drop", "sound timbre"); icon: "water_drop" },
        MenuItem { text: Tr.trCtx("Felt", "sound timbre"); icon: "piano" },
        MenuItem { text: Tr.trCtx("Breeze", "sound timbre"); icon: "air" }
    ]

    function setGen(key: string, value: var): void {
        const g = Object.assign({}, root.gen);
        g[key] = value;
        ShellExtras.soundGen = g;
    }

    function selectTheme(id: string): void {
        ShellExtras.soundTheme = id;
        Quickshell.execDetached(["python3", Audio.soundsScript, "aplicar", id]);
        previewTimer.restart();
    }

    function generate(): void {
        if (root.generating)
            return;
        root.generating = true;
        const g = root.gen;
        genProc.command = ["python3", Audio.soundsScript, "gerar", g.estilo ?? "gota",
            "--tom", String(g.tom ?? -7), "--eco", String(g.eco ?? 0.4), "--cauda", String(g.cauda ?? 0.6),
            "--volume", String(g.volume ?? 1.0), "--ritmo", String(g.ritmo ?? 1.0)];
        genProc.running = true;
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // espera o Audio reler o tema antes da prévia
        Timer {
            id: previewTimer

            interval: 400
            onTriggered: Audio.previewSound("message-new-instant")
        }

        Process {
            id: listProc

            running: true
            command: ["python3", Audio.soundsScript, "listar"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        root.themes = JSON.parse(text);
                    } catch (e) {}
                }
            }
        }

        Process {
            id: genProc

            onExited: code => {
                root.generating = false;
                if (code !== 0)
                    return;
                const id = "calmo-" + (root.gen.estilo ?? "gota");
                if (ShellExtras.soundTheme === id) {
                    Audio.reloadSoundTheme();
                    previewTimer.restart();
                } else {
                    root.selectTheme(id);
                }
                listProc.running = true;
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("Theme")
        }

        RowButton {
            first: true
            last: root.themes.length === 0
            icon: ShellExtras.soundTheme === "" ? "check" : "music_note"
            text: Tr.tr("Eclipse default")
            subtext: Tr.tr("Sounds built into the shell")
            onClicked: root.selectTheme("")
        }

        Repeater {
            model: root.themes

            RowButton {
                required property var modelData
                required property int index

                last: index === root.themes.length - 1
                icon: ShellExtras.soundTheme === modelData.id ? "check" : "music_note"
                text: modelData.nome
                subtext: modelData.id
                onClicked: root.selectTheme(modelData.id)
            }
        }

        SectionHeader {
            text: Tr.tr("Listen")
        }

        Flow {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Repeater {
                model: [
                    { ev: "message-new-instant", icon: "notifications", label: Tr.tr("Notification") },
                    { ev: "dialog-information", icon: "info", label: Tr.tr("Information") },
                    { ev: "dialog-warning", icon: "warning", label: Tr.tr("Warning") },
                    { ev: "dialog-error", icon: "error", label: Tr.tr("Error") },
                    { ev: "audio-volume-change", icon: "volume_up", label: Tr.tr("Volume") },
                    { ev: "screen-capture", icon: "screenshot", label: Tr.tr("Screenshot") },
                    { ev: "screen-record-start", icon: "screen_record", label: Tr.tr("Recording") },
                    { ev: "desktop-screen-lock", icon: "lock", label: Tr.tr("Lock") },
                    { ev: "desktop-login", icon: "lock_open", label: Tr.tr("Unlock") },
                    { ev: "device-added", icon: "usb", label: Tr.tr("USB connected") },
                    { ev: "device-removed", icon: "usb_off", label: Tr.tr("USB removed") },
                    { ev: "power-plug", icon: "power", label: Tr.tr("Plugged in") },
                    { ev: "battery-low", icon: "battery_alert", label: Tr.tr("Low battery") },
                    { ev: "complete", icon: "task_alt", label: Tr.tr("Completed") }
                ]

                IconTextButton {
                    required property var modelData

                    icon: modelData.icon
                    text: modelData.label
                    enabled: ShellExtras.soundTheme !== "" && !!Audio.themeSounds[modelData.ev]
                    onClicked: Audio.previewSound(modelData.ev)
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Sounds on")
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            Layout.bottomMargin: Tokens.spacing.medium
            text: Tr.tr("Turn off the sounds you don't want to hear")
            color: Colours.palette.m3outline
            font: Tokens.font.body.small
            wrapMode: Text.WordWrap
        }

        ToggleRow {
            first: true
            text: Tr.tr("Notifications")
            checked: ShellExtras.notifSound
            onToggled: ShellExtras.notifSound = checked
        }

        Repeater {
            model: [
                { key: "effectTick", label: Tr.tr("Volume and buttons") },
                { key: "cameraClick", label: Tr.tr("Screenshot") },
                { key: "screenRecord", label: Tr.tr("Screen record") },
                { key: "lock", label: Tr.tr("Lock") },
                { key: "unlock", label: Tr.tr("Unlock") },
                { key: "chargingStarted", label: Tr.tr("Plugged in") },
                { key: "lowBattery", label: Tr.tr("Low battery") }
            ]

            ToggleRow {
                required property var modelData
                required property int index

                last: index === 6
                text: modelData.label
                checked: GlobalConfig.audio.sounds[modelData.key]
                onToggled: {
                    GlobalConfig.audio.sounds[modelData.key] = checked;
                    GlobalConfig.save();
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Edit calm theme")
        }

        StyledText {
            Layout.fillWidth: true
            Layout.leftMargin: Tokens.padding.small
            Layout.bottomMargin: Tokens.spacing.medium
            text: Tr.tr("Make your own theme. Adjust it and tap \"Generate and apply\" to hear it.")
            color: Colours.palette.m3outline
            font: Tokens.font.body.small
            wrapMode: Text.WordWrap
        }

        SelectRow {
            first: true
            label: Tr.tr("Timbre")
            menuItems: root.styleItems
            active: root.styleItems[Math.max(0, root.styles.indexOf(root.gen.estilo ?? "gota"))]
            onSelected: item => root.setGen("estilo", root.styles[root.styleItems.indexOf(item)] ?? "gota")
        }

        StepperRow {
            label: Tr.tr("Pitch")
            subtext: Tr.tr("Semitones; negative = lower")
            value: root.gen.tom ?? -7
            from: -14
            to: 7
            stepSize: 1
            onMoved: v => root.setGen("tom", v)
        }

        SliderRow {
            icon: "graphic_eq"
            label: Tr.tr("Echo")
            value: root.gen.eco ?? 0.4
            valueLabel: Math.round(value * 100) + "%"
            onMoved: v => root.setGen("eco", Math.round(v * 100) / 100)
        }

        SliderRow {
            icon: "timelapse"
            label: Tr.tr("Echo length")
            // 0.1x – 1.5x
            value: ((root.gen.cauda ?? 0.6) - 0.1) / 1.4
            valueLabel: (0.1 + value * 1.4).toFixed(1) + "x"
            onMoved: v => root.setGen("cauda", Math.round((0.1 + v * 1.4) * 100) / 100)
        }

        SliderRow {
            icon: "speed"
            label: Tr.tr("Pace")
            // espaçamento entre notas: 0.5x (rápido) – 2x (lento)
            value: ((root.gen.ritmo ?? 1.0) - 0.5) / 1.5
            valueLabel: (0.5 + value * 1.5).toFixed(1) + "x"
            onMoved: v => root.setGen("ritmo", Math.round((0.5 + v * 1.5) * 100) / 100)
        }

        SliderRow {
            icon: "volume_up"
            label: Tr.tr("Theme volume")
            // 0.3x – 2x
            value: ((root.gen.volume ?? 1.0) - 0.3) / 1.7
            valueLabel: (0.3 + value * 1.7).toFixed(1) + "x"
            onMoved: v => root.setGen("volume", Math.round((0.3 + v * 1.7) * 100) / 100)
        }

        RowButton {
            icon: root.generating ? "hourglass_top" : "auto_awesome"
            text: root.generating ? Tr.tr("Generating…") : Tr.tr("Generate and apply")
            subtext: Tr.tr("Saved to ~/.local/share/sounds/calmo-%1").arg(root.gen.estilo ?? "gota")
            disabled: root.generating
            onClicked: root.generate()
        }

        RowButton {
            last: true
            icon: "restart_alt"
            text: Tr.tr("Reset to defaults")
            onClicked: ShellExtras.soundGen = ({ estilo: root.gen.estilo ?? "gota", tom: -7, eco: 0.4, cauda: 0.6, volume: 1.0, ritmo: 1.0 })
        }
    }
}
