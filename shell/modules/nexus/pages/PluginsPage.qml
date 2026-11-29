pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import qs.i18n

// Plugins: extras que não vêm no Eclipse.
//  (o relógio do end-4 fica em Área de trabalho)
//  - Tailscale: ícone + popout na barra (services/Tailscale.qml, ShellExtras.pluginTailscale)
//  - Fetch do terminal (~/.config/fastfetch/greeting-mode, lido pelo fish_greeting)
//  - OpenRGB: liga/desliga, dinâmico (cor do wallpaper), rainbow, cor fixa, duas cores ou efeitos (eclipse-rgb.service)
PageBase {
    id: root

    title: Tr.tr("Plugins")

    readonly property string home: Quickshell.env("HOME")

    // ---------- Fetch do terminal ----------
    readonly property list<string> fetchModes: ["planet", "plain", "off"]
    readonly property list<MenuItem> fetchItems: [
        MenuItem { text: Tr.tr("Animated planet") },
        MenuItem { text: Tr.tr("Default fastfetch") },
        MenuItem { text: Tr.tr("None") }
    ]
    property string fetchMode: "planet"

    readonly property FileView fetchModeFile: FileView {
        path: `${root.home}/.config/fastfetch/greeting-mode`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.fetchMode = text().trim() || "planet"
        onLoadFailed: root.fetchMode = "planet"
    }

    function setFetchMode(mode: string): void {
        root.fetchMode = mode;
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" > "$HOME/.config/fastfetch/greeting-mode"', "sh", mode]);
    }

    // ---------- OpenRGB ----------
    // O eclipse-rgb.service fica sempre ligado e segue ~/.config/eclipse-rgb/config.json
    readonly property list<string> rgbModes: ["dynamic", "rainbow", "custom", "dual", "pattern", "swirl", "breathe", "wave"]
    readonly property list<MenuItem> rgbModeItems: [
        MenuItem { text: Tr.tr("Dynamic (wallpaper color)") },
        MenuItem { text: Tr.tr("Rainbow") },
        MenuItem { text: Tr.tr("Solid color") },
        MenuItem { text: Tr.tr("Two colors") },
        MenuItem { text: Tr.tr("LED Editor drawing") },
        MenuItem { text: Tr.tr("Swirl") },
        MenuItem { text: Tr.tr("Breathing") },
        MenuItem { text: Tr.tr("Wave") }
    ]
    // Efeitos animados que deixam escolher a cor (o rainbow já é arco-íris)
    readonly property bool rgbColoredEffect: ["swirl", "breathe", "wave"].includes(rgbMode)
    readonly property list<string> rgbEffectColors: ["wallpaper", "custom", "rainbow"]
    readonly property list<MenuItem> rgbEffectColorItems: [
        MenuItem { text: Tr.tr("Wallpaper color") },
        MenuItem { text: Tr.tr("Solid color") },
        MenuItem { text: Tr.tr("Rainbow") }
    ]
    property bool rgbEnabled: true
    property string rgbMode: "dynamic"
    property real rgbSpeed: 5
    property string rgbColor: "FF0000"
    property string rgbEffectColor: "wallpaper"
    readonly property bool rgbShowsColor: rgbMode === "custom" || (rgbColoredEffect && rgbEffectColor === "custom")
    property real rgbBrightness: 100
    property real rgbSaturation: 100
    // Duas cores: uma em cada faixa de canto das ventoinhas (RAM e placa-mãe meio a meio)
    property list<string> rgbDualColors: ["00FFD5", "FF1A8C"]
    property string rgbDualRing: "split"
    // Cores das duas faixas: do wallpaper (primary + tertiary/secondary) ou escolhidas
    property string rgbDualSource: "custom"
    property bool rgbDualSwap: false
    readonly property bool rgbDualCustom: rgbMode === "dual" && rgbDualSource !== "wallpaper"
    readonly property list<string> rgbDualSources: ["wallpaper", "custom"]
    readonly property list<MenuItem> rgbDualSourceItems: [
        MenuItem { text: Tr.tr("From the wallpaper") },
        MenuItem { text: Tr.tr("Chosen") }
    ]
    readonly property list<string> rgbDualRings: ["split", "a", "b"]
    readonly property list<MenuItem> rgbDualRingItems: [
        MenuItem { text: Tr.tr("Half of each") },
        MenuItem { text: Tr.tr("1st side color") },
        MenuItem { text: Tr.tr("2nd side color") }
    ]
    // Chaves do config.json que a página não edita (layout das ventoinhas etc.): preservadas ao salvar
    property var rgbRaw: ({})
    // Predefinições do modo duas cores (cores já pensadas pro LED, saturadas)
    readonly property var rgbDualPresets: [
        { name: "Miku", colors: ["00FFD5", "FF1A8C"] },
        { name: "Sakura Miku", colors: ["FF3C9A", "FFFFFF"] },
        { name: "Vaporwave", colors: ["FF00C8", "00C8FF"] },
        { name: Tr.tr("Fire and ice"), colors: ["FF4000", "0080FF"] }
    ]
    readonly property list<MenuItem> rgbDualPresetItems: [
        MenuItem { text: root.rgbDualPresets[0].name },
        MenuItem { text: root.rgbDualPresets[1].name },
        MenuItem { text: root.rgbDualPresets[2].name },
        MenuItem { text: root.rgbDualPresets[3].name },
        MenuItem { text: Tr.tr("Custom") }
    ]
    readonly property int rgbDualPreset: {
        for (let i = 0; i < rgbDualPresets.length; i++)
            if (rgbDualPresets[i].colors[0] === rgbDualColors[0] && rgbDualPresets[i].colors[1] === rgbDualColors[1])
                return i;
        return rgbDualPresets.length;
    }

    function setDualColor(index: int, hex: string): void {
        const c = [root.rgbDualColors[0], root.rgbDualColors[1]];
        c[index] = hex;
        root.rgbDualColors = c;
    }

    readonly property FileView rgbConfig: FileView {
        path: `${root.home}/.config/eclipse-rgb/config.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const c = JSON.parse(text());
                root.rgbRaw = c;
                root.rgbEnabled = c.enabled ?? true;
                root.rgbMode = c.mode ?? "dynamic";
                root.rgbSpeed = c.speed ?? 5;
                root.rgbColor = c.color ?? "FF0000";
                root.rgbEffectColor = c.effectColor ?? "wallpaper";
                root.rgbBrightness = c.brightness ?? 100;
                root.rgbSaturation = c.saturation ?? 100;
                if (Array.isArray(c.dualColors) && c.dualColors.length === 2)
                    root.rgbDualColors = c.dualColors.map(x => String(x).replace(/^#/, "").toUpperCase());
                root.rgbDualRing = c.dualRing ?? "split";
                root.rgbDualSource = c.dualSource ?? "custom";
                root.rgbDualSwap = c.dualSwap ?? false;
            } catch (e) {}
        }
    }

    function saveRgb(): void {
        const raw = Object.assign({}, root.rgbRaw);
        delete raw.dualSplit;
        rgbConfig.setText(JSON.stringify(Object.assign(raw, {
            enabled: root.rgbEnabled,
            mode: root.rgbMode,
            speed: root.rgbSpeed,
            color: root.rgbColor,
            effectColor: root.rgbEffectColor,
            brightness: root.rgbBrightness,
            saturation: root.rgbSaturation,
            dualColors: [root.rgbDualColors[0], root.rgbDualColors[1]],
            dualRing: root.rgbDualRing,
            dualSource: root.rgbDualSource,
            dualSwap: root.rgbDualSwap
        }), null, 4) + "\n");
        // Garante o serviço ligado (antes o "seguir wallpaper" desligava ele)
        Quickshell.execDetached(["systemctl", "--user", "enable", "--now", "eclipse-rgb.service"]);
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Tailscale
        SectionHeader {
            first: true
            text: Tr.tr("Tailscale")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("Bar icon")
            subtext: Tr.tr("Status, devices, exit node and accounts in a popout")
            checked: ShellExtras.pluginTailscale
            onToggled: ShellExtras.pluginTailscale = checked
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "open_in_new"
            text: Tr.tr("Admin console")
            subtext: Tr.tr("login.tailscale.com")
            onClicked: Qt.openUrlExternally("https://login.tailscale.com/admin/machines")
        }

        // Fetch
        SectionHeader {
            text: Tr.tr("Terminal fetch")
        }

        SelectRow {
            first: true
            last: true
            label: Tr.tr("When opening the terminal")
            subtext: Tr.tr("Applies to newly opened terminals")
            menuItems: root.fetchItems
            active: root.fetchItems[Math.max(0, root.fetchModes.indexOf(root.fetchMode))]
            onSelected: item => root.setFetchMode(root.fetchModes[root.fetchItems.indexOf(item)])
        }

        // OpenRGB
        SectionHeader {
            text: Tr.tr("OpenRGB")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: Tr.tr("RGB on")
            subtext: root.rgbEnabled ? Tr.tr("Motherboard and RAM lit") : Tr.tr("All LEDs off")
            checked: root.rgbEnabled
            onToggled: {
                root.rgbEnabled = checked;
                root.saveRgb();
            }
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            icon: "brightness_6"
            label: Tr.tr("Brightness")
            value: root.rgbBrightness / 100
            valueLabel: Math.round(root.rgbBrightness) + "%"
            onMoved: v => root.rgbBrightness = Math.max(5, Math.round(v * 100))
            onReleased: root.saveRgb()
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            icon: "contrast"
            label: Tr.tr("Saturation")
            value: root.rgbSaturation / 100
            valueLabel: Math.round(root.rgbSaturation) + "%"
            onMoved: v => root.rgbSaturation = Math.round(v * 100)
            onReleased: root.saveRgb()
        }

        SelectRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            label: Tr.tr("Effect")
            subtext: ({
                    rainbow: Tr.tr("Spinning rainbow, synced across everything"),
                    custom: Tr.tr("A single color, no effect"),
                    dual: Tr.tr("One fixed color on each strip of the fans"),
                    pattern: Tr.tr("Each LED with the color painted in the LED Editor"),
                    swirl: Tr.tr("Spinning light with a trail, like a swirl"),
                    breathe: Tr.tr("Slowly fades in and out"),
                    wave: Tr.tr("Waves of light running through the LEDs")
                })[root.rgbMode] ?? Tr.tr("The LEDs change along with the color scheme")
            menuItems: root.rgbModeItems
            active: root.rgbModeItems[Math.max(0, root.rgbModes.indexOf(root.rgbMode))]
            onSelected: item => {
                root.rgbMode = root.rgbModes[root.rgbModeItems.indexOf(item)];
                root.saveRgb();
            }
        }

        SliderRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "rainbow" || root.rgbColoredEffect
            enabled: root.rgbEnabled
            icon: "speed"
            label: Tr.tr("Effect speed")
            value: (root.rgbSpeed - 1) / 9
            valueLabel: String(Math.round(root.rgbSpeed))
            onMoved: v => root.rgbSpeed = Math.round(1 + v * 9)
            onReleased: root.saveRgb()
        }

        SelectRow {
            Layout.fillWidth: true
            visible: root.rgbColoredEffect
            enabled: root.rgbEnabled
            label: Tr.tr("Effect color")
            menuItems: root.rgbEffectColorItems
            active: root.rgbEffectColorItems[Math.max(0, root.rgbEffectColors.indexOf(root.rgbEffectColor))]
            onSelected: item => {
                root.rgbEffectColor = root.rgbEffectColors[root.rgbEffectColorItems.indexOf(item)];
                root.saveRgb();
            }
        }

        SliderRow {
            Layout.fillWidth: true
            visible: root.rgbShowsColor
            enabled: root.rgbEnabled
            icon: "palette"
            label: Tr.tr("Hue")
            value: Math.max(0, Qt.color("#" + root.rgbColor).hsvHue)
            valueLabel: "#" + root.rgbColor
            onMoved: v => root.rgbColor = Qt.hsva(Math.min(v, 0.999), 1, 1, 1).toString().slice(1).toUpperCase()
            onReleased: root.saveRgb()
        }

        TextFieldRow {
            Layout.fillWidth: true
            visible: root.rgbShowsColor
            enabled: root.rgbEnabled
            label: Tr.tr("Color code")
            subtext: Tr.tr("Hex, e.g. #FF8800")
            smallField: true
            value: "#" + root.rgbColor
            placeholderText: "#RRGGBB"
            onEditingFinished: value => {
                const hex = value.trim().replace(/^#/, "").toUpperCase();
                if (!/^[0-9A-F]{6}$/.test(hex) || hex === root.rgbColor)
                    return;
                root.rgbColor = hex;
                root.saveRgb();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "dual"
            enabled: root.rgbEnabled
            label: Tr.tr("Strip colors")
            subtext: root.rgbDualSource === "wallpaper" ? Tr.tr("Two scheme colors, they change with the wallpaper") : Tr.tr("The two colors chosen below")
            menuItems: root.rgbDualSourceItems
            active: root.rgbDualSourceItems[Math.max(0, root.rgbDualSources.indexOf(root.rgbDualSource))]
            onSelected: item => {
                root.rgbDualSource = root.rgbDualSources[root.rgbDualSourceItems.indexOf(item)];
                root.saveRgb();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            visible: root.rgbDualCustom
            enabled: root.rgbEnabled
            label: Tr.tr("Preset")
            menuItems: root.rgbDualPresetItems
            active: root.rgbDualPresetItems[root.rgbDualPreset]
            onSelected: item => {
                const i = root.rgbDualPresetItems.indexOf(item);
                if (i >= root.rgbDualPresets.length)
                    return;
                root.rgbDualColors = [...root.rgbDualPresets[i].colors];
                root.saveRgb();
            }
        }

        Repeater {
            model: 2

            SliderRow {
                required property int index

                Layout.fillWidth: true
                visible: root.rgbDualCustom
                enabled: root.rgbEnabled
                icon: index === 0 ? "looks_one" : "looks_two"
                label: index === 0 ? Tr.tr("1st side color") : Tr.tr("2nd side color")
                value: Math.max(0, Qt.color("#" + root.rgbDualColors[index]).hsvHue)
                valueLabel: "#" + root.rgbDualColors[index]
                onMoved: v => root.setDualColor(index, Qt.hsva(Math.min(v, 0.999), 1, 1, 1).toString().slice(1).toUpperCase())
                onReleased: root.saveRgb()
            }
        }

        TextFieldRow {
            Layout.fillWidth: true
            visible: root.rgbDualCustom
            enabled: root.rgbEnabled
            label: Tr.tr("Color codes")
            subtext: Tr.tr("Both in hex, e.g. #00FFD5 #FF1A8C")
            value: "#" + root.rgbDualColors[0] + " #" + root.rgbDualColors[1]
            placeholderText: "#RRGGBB #RRGGBB"
            onEditingFinished: value => {
                const hex = (value.toUpperCase().match(/[0-9A-F]{6}/g) ?? []).slice(0, 2);
                if (hex.length !== 2 || (hex[0] === root.rgbDualColors[0] && hex[1] === root.rgbDualColors[1]))
                    return;
                root.rgbDualColors = hex;
                root.saveRgb();
            }
        }

        SelectRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "dual"
            enabled: root.rgbEnabled
            label: Tr.tr("Center ring")
            subtext: Tr.tr("Light around the center of the fans")
            menuItems: root.rgbDualRingItems
            active: root.rgbDualRingItems[Math.max(0, root.rgbDualRings.indexOf(root.rgbDualRing))]
            onSelected: item => {
                root.rgbDualRing = root.rgbDualRings[root.rgbDualRingItems.indexOf(item)];
                root.saveRgb();
            }
        }

        RowButton {
            Layout.fillWidth: true
            visible: root.rgbMode === "dual"
            enabled: root.rgbEnabled
            icon: "swap_horiz"
            text: Tr.tr("Swap sides")
            subtext: Tr.tr("Each side gets the other's color")
            onClicked: {
                if (root.rgbDualSource === "wallpaper")
                    root.rgbDualSwap = !root.rgbDualSwap;
                else
                    root.rgbDualColors = [root.rgbDualColors[1], root.rgbDualColors[0]];
                root.saveRgb();
            }
        }

        RowButton {
            Layout.fillWidth: true
            icon: "brush"
            text: Tr.tr("LED Editor")
            subtext: Tr.tr("Paint each LED of the fans, RAM and motherboard")
            onClicked: Quickshell.execDetached([`${root.home}/.local/bin/eclipse-led`])
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "build"
            text: Tr.tr("Fix RGB")
            subtext: Tr.tr("Closes the OpenRGB window and restarts the services")
            onClicked: Quickshell.execDetached([`${root.home}/.local/bin/consertar-rgb`])
        }
    }
}
