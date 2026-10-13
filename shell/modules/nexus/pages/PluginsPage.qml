pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components.controls
import qs.modules.nexus.common

// Extras: coisas que rodam fora do Caelestia mas são controladas daqui.
//  (o relógio do end-4 fica em Área de trabalho)
//  - Fetch do terminal (~/.config/fastfetch/greeting-mode, lido pelo fish_greeting)
//  - OpenRGB: liga/desliga, dinâmico (cor do wallpaper) ou rainbow (caelestia-rgb.service)
PageBase {
    id: root

    title: qsTr("Extras")

    readonly property string home: Quickshell.env("HOME")

    // ---------- Fetch do terminal ----------
    readonly property list<string> fetchModes: ["planet", "plain", "off"]
    readonly property list<MenuItem> fetchItems: [
        MenuItem { text: qsTr("Planeta animado") },
        MenuItem { text: qsTr("Fastfetch padrão") },
        MenuItem { text: qsTr("Nenhum") }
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
    readonly property list<string> rgbModes: ["dynamic", "rainbow", "custom"]
    readonly property list<MenuItem> rgbModeItems: [
        MenuItem { text: qsTr("Dinâmico (cor do wallpaper)") },
        MenuItem { text: qsTr("Rainbow") },
        MenuItem { text: qsTr("Cor fixa") }
    ]
    property bool rgbEnabled: true
    property string rgbMode: "dynamic"
    property real rgbSpeed: 5
    property string rgbColor: "FF0000"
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

        // Fetch
        SectionHeader {
            first: true
            text: qsTr("Fetch do terminal")
        }

        SelectRow {
            first: true
            last: true
            label: qsTr("Ao abrir o terminal")
            subtext: qsTr("Vale para os próximos terminais abertos")
            menuItems: root.fetchItems
            active: root.fetchItems[Math.max(0, root.fetchModes.indexOf(root.fetchMode))]
            onSelected: item => root.setFetchMode(root.fetchModes[root.fetchItems.indexOf(item)])
        }

        // OpenRGB
        SectionHeader {
            text: qsTr("OpenRGB")
        }

        ToggleRow {
            first: true
            Layout.fillWidth: true
            text: qsTr("RGB ligado")
            subtext: root.rgbEnabled ? qsTr("Placa-mãe e memórias acesas") : qsTr("Todos os LEDs apagados")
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
            label: qsTr("Brilho")
            value: root.rgbBrightness / 100
            valueLabel: Math.round(root.rgbBrightness) + "%"
            onMoved: v => root.rgbBrightness = Math.max(5, Math.round(v * 100))
            onReleased: root.saveRgb()
        }

        SliderRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            icon: "contrast"
            label: qsTr("Saturação")
            value: root.rgbSaturation / 100
            valueLabel: Math.round(root.rgbSaturation) + "%"
            onMoved: v => root.rgbSaturation = Math.round(v * 100)
            onReleased: root.saveRgb()
        }

        SelectRow {
            Layout.fillWidth: true
            enabled: root.rgbEnabled
            label: qsTr("Efeito")
            subtext: root.rgbMode === "rainbow" ? qsTr("Arco-íris girando, sincronizado em tudo") : root.rgbMode === "custom" ? qsTr("Uma cor só, sem efeito") : qsTr("Os LEDs mudam junto com o esquema de cores")
            menuItems: root.rgbModeItems
            active: root.rgbModeItems[Math.max(0, root.rgbModes.indexOf(root.rgbMode))]
            onSelected: item => {
                root.rgbMode = root.rgbModes[root.rgbModeItems.indexOf(item)];
                root.saveRgb();
            }
        }

        SliderRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "rainbow"
            enabled: root.rgbEnabled
            icon: "speed"
            label: qsTr("Velocidade do rainbow")
            value: (root.rgbSpeed - 1) / 9
            valueLabel: String(Math.round(root.rgbSpeed))
            onMoved: v => root.rgbSpeed = Math.round(1 + v * 9)
            onReleased: root.saveRgb()
        }

        SliderRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "custom"
            enabled: root.rgbEnabled
            icon: "palette"
            label: qsTr("Matiz")
            value: Math.max(0, Qt.color("#" + root.rgbColor).hsvHue)
            valueLabel: "#" + root.rgbColor
            onMoved: v => root.rgbColor = Qt.hsva(Math.min(v, 0.999), 1, 1, 1).toString().slice(1).toUpperCase()
            onReleased: root.saveRgb()
        }

        TextFieldRow {
            Layout.fillWidth: true
            visible: root.rgbMode === "custom"
            enabled: root.rgbEnabled
            label: qsTr("Código da cor")
            subtext: qsTr("Hex, ex.: #FF8800")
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
            text: qsTr("Consertar RGB")
            subtext: qsTr("Fecha a interface do OpenRGB e reinicia os serviços")
            onClicked: Quickshell.execDetached([`${root.home}/.local/bin/consertar-rgb`])
        }
    }
}
