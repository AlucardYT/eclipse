pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components.controls
import qs.modules.nexus.common
import qs.services
import qs.i18n

// Plugins: extras que não vêm no Caelestia.
//  (o relógio do end-4 fica em Área de trabalho)
//  - Tailscale: ícone + popout na barra (services/Tailscale.qml, ShellExtras.pluginTailscale)
//  - Fetch do terminal (~/.config/fastfetch/greeting-mode, lido pelo fish_greeting)
//  - OpenRGB: liga/desliga, dinâmico (cor do wallpaper), rainbow, cor fixa ou efeitos (caelestia-rgb.service)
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
    // O caelestia-rgb.service fica sempre ligado e segue ~/.config/caelestia-rgb/config.json
    readonly property list<string> rgbModes: ["dynamic", "rainbow", "custom", "swirl", "breathe", "wave"]
    readonly property list<MenuItem> rgbModeItems: [
        MenuItem { text: Tr.tr("Dinâmico (cor do wallpaper)") },
        MenuItem { text: Tr.tr("Rainbow") },
        MenuItem { text: Tr.tr("Cor fixa") },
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

    readonly property FileView rgbConfig: FileView {
        path: `${root.home}/.config/caelestia-rgb/config.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const c = JSON.parse(text());
                root.rgbEnabled = c.enabled ?? true;
                root.rgbMode = c.mode ?? "dynamic";
                root.rgbSpeed = c.speed ?? 5;
                root.rgbColor = c.color ?? "FF0000";
                root.rgbEffectColor = c.effectColor ?? "wallpaper";
                root.rgbBrightness = c.brightness ?? 100;
                root.rgbSaturation = c.saturation ?? 100;
            } catch (e) {}
        }
    }

    function saveRgb(): void {
        rgbConfig.setText(JSON.stringify({
            enabled: root.rgbEnabled,
            mode: root.rgbMode,
            speed: root.rgbSpeed,
            color: root.rgbColor,
            effectColor: root.rgbEffectColor,
            brightness: root.rgbBrightness,
            saturation: root.rgbSaturation
        }, null, 4) + "\n");
        // Garante o serviço ligado (antes o "seguir wallpaper" desligava ele)
        Quickshell.execDetached(["systemctl", "--user", "enable", "--now", "caelestia-rgb.service"]);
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
