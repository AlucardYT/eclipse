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
        MenuItem { text: Tr.tr("Planeta animado") },
        MenuItem { text: Tr.tr("Fastfetch padrão") },
        MenuItem { text: Tr.tr("Nenhum") }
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
        MenuItem { text: Tr.tr("Dinâmico (cor do wallpaper)") },
        MenuItem { text: Tr.tr("Rainbow") },
        MenuItem { text: Tr.tr("Cor fixa") },
        MenuItem { text: Tr.tr("Duas cores") },
        MenuItem { text: Tr.tr("Desenho do Editor de LED") },
        MenuItem { text: Tr.tr("Redemoinho") },
        MenuItem { text: Tr.tr("Respirar") },
        MenuItem { text: Tr.tr("Onda") }
    ]
    // Efeitos animados que deixam escolher a cor (o rainbow já é arco-íris)
    readonly property bool rgbColoredEffect: ["swirl", "breathe", "wave"].includes(rgbMode)
    readonly property list<string> rgbEffectColors: ["wallpaper", "custom", "rainbow"]
    readonly property list<MenuItem> rgbEffectColorItems: [
        MenuItem { text: Tr.tr("Cor do wallpaper") },
        MenuItem { text: Tr.tr("Cor fixa") },
        MenuItem { text: Tr.tr("Arco-íris") }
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
        MenuItem { text: Tr.tr("Do wallpaper") },
        MenuItem { text: Tr.tr("Escolhidas") }
    ]
    readonly property list<string> rgbDualRings: ["split", "a", "b"]
    readonly property list<MenuItem> rgbDualRingItems: [
        MenuItem { text: Tr.tr("Metade de cada") },
        MenuItem { text: Tr.tr("Cor do 1º lado") },
        MenuItem { text: Tr.tr("Cor do 2º lado") }
    ]
    // Chaves do config.json que a página não edita (layout das ventoinhas etc.): preservadas ao salvar
    property var rgbRaw: ({})
    // Predefinições do modo duas cores (cores já pensadas pro LED, saturadas)
    readonly property var rgbDualPresets: [
        { name: "Miku", colors: ["00FFD5", "FF1A8C"] },
        { name: "Sakura Miku", colors: ["FF3C9A", "FFFFFF"] },
        { name: "Vaporwave", colors: ["FF00C8", "00C8FF"] },
        { name: Tr.tr("Fogo e gelo"), colors: ["FF4000", "0080FF"] }
    ]
    readonly property list<MenuItem> rgbDualPresetItems: [
        MenuItem { text: root.rgbDualPresets[0].name },
        MenuItem { text: root.rgbDualPresets[1].name },
        MenuItem { text: root.rgbDualPresets[2].name },
        MenuItem { text: root.rgbDualPresets[3].name },
        MenuItem { text: Tr.tr("Personalizado") }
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
            text: Tr.tr("Ícone na barra")
            subtext: Tr.tr("Status, dispositivos, nó de saída e contas num popout")
            checked: ShellExtras.pluginTailscale
            onToggled: ShellExtras.pluginTailscale = checked
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "open_in_new"
            text: Tr.tr("Painel de admin")
            subtext: Tr.tr("login.tailscale.com")
            onClicked: Qt.openUrlExternally("https://login.tailscale.com/admin/machines")
        }

        // Fetch
        SectionHeader {
            text: Tr.tr("Fetch do terminal")
        }

        SelectRow {
            first: true
            last: true
            label: Tr.tr("Ao abrir o terminal")
            subtext: Tr.tr("Vale para os próximos terminais abertos")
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
            text: Tr.tr("RGB ligado")
            subtext: root.rgbEnabled ? Tr.tr("Placa-mãe e memórias acesas") : Tr.tr("Todos os LEDs apagados")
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
            label: Tr.tr("Brilho")
            value: root.rgbBrightness / 100
            valueLabel: Math.round(root.rgbBrightness) + "%"
            onMoved: v => root.rgbBrightness = Math.max(5, Math.round(v * 100))
            onReleased: root.saveRgb()
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            icon: "contrast"
            label: Tr.tr("Saturação")
            value: root.rgbSaturation / 100
            valueLabel: Math.round(root.rgbSaturation) + "%"
            onMoved: v => root.rgbSaturation = Math.round(v * 100)
            onReleased: root.saveRgb()
        }

        SelectRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            label: Tr.tr("Efeito")
            subtext: ({
                    rainbow: Tr.tr("Arco-íris girando, sincronizado em tudo"),
                    custom: Tr.tr("Uma cor só, sem efeito"),
                    dual: Tr.tr("Uma cor fixa em cada faixa das ventoinhas"),
                    pattern: Tr.tr("Cada LED com a cor pintada no Editor de LED"),
                    swirl: Tr.tr("Luz girando com rastro, como um redemoinho"),
                    breathe: Tr.tr("Acende e apaga devagar"),
                    wave: Tr.tr("Ondas de luz passando pelos LEDs")
                })[root.rgbMode] ?? Tr.tr("Os LEDs mudam junto com o esquema de cores")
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
            label: Tr.tr("Velocidade do efeito")
            value: (root.rgbSpeed - 1) / 9
            valueLabel: String(Math.round(root.rgbSpeed))
            onMoved: v => root.rgbSpeed = Math.round(1 + v * 9)
            onReleased: root.saveRgb()
        }

        SelectRow {
            Layout.fillWidth: true
            visible: root.rgbColoredEffect
            enabled: root.rgbEnabled
            label: Tr.tr("Cor do efeito")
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
            label: Tr.tr("Matiz")
            value: Math.max(0, Qt.color("#" + root.rgbColor).hsvHue)
            valueLabel: "#" + root.rgbColor
            onMoved: v => root.rgbColor = Qt.hsva(Math.min(v, 0.999), 1, 1, 1).toString().slice(1).toUpperCase()
            onReleased: root.saveRgb()
        }

        TextFieldRow {
            Layout.fillWidth: true
            visible: root.rgbShowsColor
            enabled: root.rgbEnabled
            label: Tr.tr("Código da cor")
            subtext: Tr.tr("Hex, ex.: #FF8800")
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
            label: Tr.tr("Cores das faixas")
            subtext: root.rgbDualSource === "wallpaper" ? Tr.tr("Duas cores do esquema, mudam junto com o wallpaper") : Tr.tr("As duas cores escolhidas aqui embaixo")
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
            label: Tr.tr("Predefinição")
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
                label: index === 0 ? Tr.tr("Cor do 1º lado") : Tr.tr("Cor do 2º lado")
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
            label: Tr.tr("Códigos das cores")
            subtext: Tr.tr("Os dois em hex, ex.: #00FFD5 #FF1A8C")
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
            label: Tr.tr("Anel do meio")
            subtext: Tr.tr("Luz em volta do centro das ventoinhas")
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
            text: Tr.tr("Trocar os lados")
            subtext: Tr.tr("A cor de um lado vai para o outro")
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
            text: Tr.tr("Editor de LED")
            subtext: Tr.tr("Pinte cada LED das ventoinhas, da memória e da placa-mãe")
            onClicked: Quickshell.execDetached([`${root.home}/.local/bin/eclipse-led`])
        }

        RowButton {
            last: true
            Layout.fillWidth: true
            icon: "build"
            text: Tr.tr("Consertar RGB")
            subtext: Tr.tr("Fecha a interface do OpenRGB e reinicia os serviços")
            onClicked: Quickshell.execDetached([`${root.home}/.local/bin/consertar-rgb`])
        }
    }
}
