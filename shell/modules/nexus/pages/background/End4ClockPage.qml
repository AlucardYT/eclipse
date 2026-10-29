pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Relógio da área de trabalho: estilos Caelestia, cookie e digital, posicionados pelo esquema do end-4
// (código em modules/end4; o estilo Caelestia usa modules/background/DesktopClock.qml).
// Edita ~/.config/illogical-impulse/config.json, que o end4 observa e recarrega sozinho.
PageBase {
    id: root
    title: Tr.tr("Relógio na área de trabalho")
    isSubPage: true

    property var clock: ({})

    function readConfig() {
        try {
            const data = JSON.parse(root.configFile.text());
            root.clock = data?.background?.widgets?.clock ?? {};
        } catch (e) {
            root.clock = {};
        }
    }

    // path: lista de chaves dentro de background.widgets.clock
    function setOption(path, value) {
        let data;
        try {
            data = JSON.parse(root.configFile.text());
        } catch (e) {
            data = {};
        }
        let node = data;
        for (const key of ["background", "widgets", "clock", ...path.slice(0, -1)]) {
            if (typeof node[key] !== "object" || node[key] === null)
                node[key] = {};
            node = node[key];
        }
        node[path[path.length - 1]] = value;
        root.configFile.setText(JSON.stringify(data, null, 4));
        root.clock = data.background.widgets.clock;
    }

    function opt(path, fallback) {
        let node = root.clock;
        for (const key of path) {
            if (node === undefined || node === null)
                return fallback;
            node = node[key];
        }
        return node ?? fallback;
    }

    readonly property FileView configFile: FileView {
        path: `${Quickshell.env("HOME")}/.config/illogical-impulse/config.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.readConfig()
    }

    // Seletor de opções em chips (sem menu suspenso: os Menus do Caelestia ficavam invisíveis
    // mas ativos por cima das linhas de baixo e engoliam os cliques)
    component OptionRow: ConnectedRect {
        id: optionRow

        required property list<string> path
        required property list<string> values
        required property list<string> labels
        property string label
        property string fallback: values[0]
        readonly property string current: root.opt(path, fallback)

        Layout.fillWidth: true
        implicitHeight: optionColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: optionColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: optionRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: optionRow.labels

                    delegate: StyledRect {
                        id: chip

                        required property string modelData
                        required property int index
                        readonly property bool selected: optionRow.values[index] === optionRow.current

                        implicitWidth: chipText.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: chipText.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: chip.radius
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: root.setOption(optionRow.path, optionRow.values[chip.index])
                        }

                        StyledText {
                            id: chipText

                            anchors.centerIn: parent
                            text: chip.modelData
                            font: Tokens.font.body.small
                            color: chip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    // Ícone da caixa da frase: aleatório, nenhum ou um fixo (lista curta de fofos, comidas e objetos)
    component QuoteIconRow: ConnectedRect {
        id: iconRow

        readonly property string current: root.opt(["quote", "icon"], "random")
        // Mesma lista do sorteio no end4 (widgets/clock/CookieQuote.qml)
        readonly property var groups: [
            {
                label: Tr.tr("Fofos"),
                icons: ["favorite", "star", "pets", "cruelty_free", "flutter_dash", "emoji_nature", "local_florist", "auto_awesome", "bedtime", "cloud"]
            },
            {
                label: Tr.tr("Comidas"),
                icons: ["cookie", "icecream", "cake", "bakery_dining", "coffee", "local_pizza", "ramen_dining", "egg"]
            },
            {
                label: Tr.tr("Objetos"),
                icons: ["music_note", "diamond", "toys", "redeem", "palette", "headphones", "sports_esports", "rocket_launch"]
            },
            {
                label: Tr.tr("Distros"),
                icons: Object.keys(distroGlyphs).map(d => `distro:${d}`)
            }
        ]
        // Logos da Nerd Font (mesma tabela do end4); não entram no sorteio do "Aleatório"
        readonly property var distroGlyphs: ({
                "cachyos": "\uf385", "archlinux": "\uf303", "hyprland": "\uf359", "tux": "\uf31a",
                "debian": "\uf306", "ubuntu": "\uf31b", "fedora": "\uf30a", "linuxmint": "\uf30e",
                "manjaro": "\uf312", "nixos": "\uf313", "gentoo": "\uf30d", "opensuse": "\uf314",
                "pop_os": "\uf32a", "endeavour": "\uf322", "void": "\uf32e", "garuda": "\uf337",
                "artix": "\uf31f", "nobara": "\uf380", "kali_linux": "\uf327", "alpine": "\uf300"
            })

        Layout.fillWidth: true
        implicitHeight: iconColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: iconColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Ícone da frase")
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: [
                        {
                            value: "random",
                            icon: "shuffle",
                            label: Tr.tr("Aleatório")
                        },
                        {
                            value: "none",
                            icon: "block",
                            label: Tr.tr("Sem ícone")
                        }
                    ]

                    delegate: StyledRect {
                        id: specialChip

                        required property var modelData
                        readonly property bool selected: iconRow.current === modelData.value

                        implicitWidth: specialRow.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: specialRow.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: specialChip.radius
                            color: specialChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: root.setOption(["quote", "icon"], specialChip.modelData.value)
                        }

                        Row {
                            id: specialRow

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: specialChip.modelData.icon
                                color: specialChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: specialChip.modelData.label
                                font: Tokens.font.body.small
                                color: specialChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            }
                        }
                    }
                }
            }

            Repeater {
                model: iconRow.groups

                delegate: ColumnLayout {
                    id: group

                    required property var modelData

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall

                    StyledText {
                        text: group.modelData.label
                        font: Tokens.font.label.small
                        color: Colours.palette.m3outline
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: group.modelData.icons

                            delegate: StyledRect {
                                id: iconCell

                                required property string modelData
                                readonly property bool selected: iconRow.current === modelData

                                implicitWidth: 36
                                implicitHeight: 36
                                radius: selected ? Tokens.rounding.small : 18
                                color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                                Behavior on radius {
                                    Anim {}
                                }

                                StateLayer {
                                    radius: iconCell.radius
                                    color: iconCell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                                    onClicked: root.setOption(["quote", "icon"], iconCell.modelData)
                                }

                                readonly property bool isDistro: modelData.startsWith("distro:")

                                MaterialIcon {
                                    anchors.centerIn: parent
                                    visible: !iconCell.isDistro
                                    text: iconCell.modelData
                                    fill: 1
                                    color: iconCell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                                }

                                StyledText {
                                    anchors.centerIn: parent
                                    visible: iconCell.isDistro
                                    text: iconRow.distroGlyphs[iconCell.modelData.slice(7)] ?? ""
                                    font.family: "JetBrainsMono Nerd Font Propo"
                                    font.pixelSize: 18
                                    color: iconCell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Direção da sombra: 8 setas numa grade 3×3 (o meio fica vazio) que gravam o ângulo
    // (graus, 0 = direita, 90 = para baixo)
    component DirectionRow: ConnectedRect {
        id: dirRow

        required property list<string> path
        property string label
        readonly property real current: root.opt(path, 90)
        readonly property var directions: [
            { icon: "north_west", angle: 225 }, { icon: "north", angle: 270 }, { icon: "north_east", angle: 315 },
            { icon: "west", angle: 180 }, null, { icon: "east", angle: 0 },
            { icon: "south_west", angle: 135 }, { icon: "south", angle: 90 }, { icon: "south_east", angle: 45 }
        ]

        Layout.fillWidth: true
        implicitHeight: dirColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: dirColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: dirRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Grid {
                columns: 3
                spacing: Tokens.spacing.small

                Repeater {
                    model: dirRow.directions

                    delegate: StyledRect {
                        id: dirCell

                        required property var modelData
                        readonly property bool selected: modelData !== null && dirRow.current === modelData.angle

                        implicitWidth: 36
                        implicitHeight: 36
                        opacity: modelData === null ? 0 : 1
                        radius: selected ? Tokens.rounding.small : 18
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            disabled: dirCell.modelData === null
                            radius: dirCell.radius
                            color: dirCell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: root.setOption(dirRow.path, dirCell.modelData.angle)
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: dirCell.modelData?.icon ?? ""
                            color: dirCell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                        }
                    }
                }
            }
        }
    }

    // Modo de cor em 3 chips: Automático, Claro⇄Escuro e Personalizada (ex.: Sólida → Dividida → Degradê).
    // Chip não selecionado seleciona a última escolha dele; chip selecionado alterna/avança.
    component ColorModeRow: ConnectedRect {
        id: modeRow

        property list<string> path: ["digital", "colorMode"]
        property string label: Tr.tr("Cor do relógio")
        property list<string> customModes: ["solid", "split", "gradient"]
        property list<string> customLabels: [Tr.tr("Cor sólida"), Tr.tr("Dividida"), Tr.tr("Degradê")]
        property list<string> customIcons: ["format_color_fill", "splitscreen", "gradient"]
        readonly property string current: root.opt(path, "auto")
        property string lastTone: current === "dark" ? "dark" : "light"
        property string lastCustom: customModes.includes(current) ? current : customModes[0]
        onCurrentChanged: {
            if (current === "light" || current === "dark")
                lastTone = current;
            else if (customModes.includes(current))
                lastCustom = current;
        }

        readonly property var chips: [
            {
                selected: current === "auto",
                icon: "brightness_auto",
                label: Tr.tr("Automático"),
                next: "auto"
            },
            {
                selected: current === "light" || current === "dark",
                icon: lastTone === "light" ? "light_mode" : "dark_mode",
                label: lastTone === "light" ? Tr.tr("Claro") : Tr.tr("Escuro"),
                next: (current === "light" || current === "dark") ? (lastTone === "light" ? "dark" : "light") : lastTone
            },
            {
                selected: customModes.includes(current),
                icon: customIcons[customModes.indexOf(lastCustom)],
                label: customLabels[customModes.indexOf(lastCustom)],
                next: customModes.includes(current) ? customModes[(customModes.indexOf(current) + 1) % customModes.length] : lastCustom
            }
        ]

        Layout.fillWidth: true
        implicitHeight: modeColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: modeColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: modeRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Repeater {
                    model: modeRow.chips

                    delegate: StyledRect {
                        id: modeChip

                        required property var modelData
                        required property int index
                        readonly property bool selected: modelData.selected
                        // Os chips que alternam mostram uma setinha quando selecionados
                        readonly property bool cycles: selected && (index === 1 || (index === 2 && modeRow.customModes.length > 1))

                        implicitWidth: modeChipRow.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: modeChipRow.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: modeChip.radius
                            color: modeChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: root.setOption(modeRow.path, modeChip.modelData.next)
                        }

                        Row {
                            id: modeChipRow

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modeChip.modelData.icon
                                color: modeChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            }

                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modeChip.modelData.label
                                font: Tokens.font.body.small
                                color: modeChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            }

                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: modeChip.cycles
                                text: "sync_alt"
                                color: Colours.palette.m3onSecondary
                            }
                        }
                    }
                }
            }
        }
    }

    // Cor do relógio: dinâmica (segue o wallpaper) ou fixa ("#rrggbb")
    component ColorSpecRow: ConnectedRect {
        id: colorRow

        required property list<string> path
        property string label
        property string fallback: "auto"
        readonly property string current: root.opt(path, fallback)
        readonly property list<string> dynamicValues: ["primary", "secondary", "tertiary", "primaryContainer", "onSurface"]
        readonly property list<string> dynamicLabels: [Tr.tr("Primária"), Tr.tr("Secundária"), Tr.tr("Terciária"), Tr.tr("Container"), Tr.tr("Texto")]
        // Tom das cores dinâmicas ("papel@light"/"papel@dark"); fica guardado aqui enquanto a cor escolhida é fixa
        readonly property string currentRole: current.split("@")[0]
        property string tone: current.includes("@dark") ? "dark" : "light"
        onCurrentChanged: if (current.includes("@")) tone = current.split("@")[1]
        readonly property list<string> presets: ["#ffffff", "#1a1a1a", "#ff4d4d", "#ff6fb5", "#a970ff", "#4d7cff", "#3dd6e0", "#4ddb7a", "#ffd84d", "#ff9a3d"]

        // Mesma conta do end4 (ClockWidget.resolveColor) para a bolinha mostrar a cor que vai sair
        function dynamicColour(value: string): color {
            let c;
            switch (value) {
            case "primary": c = Colours.palette.m3primary; break;
            case "secondary": c = Colours.palette.m3secondary; break;
            case "tertiary": c = Colours.palette.m3tertiary; break;
            case "primaryContainer": c = Colours.palette.m3primaryContainer; break;
            case "onSurface": c = Colours.palette.m3onSurface; break;
            default: return "transparent";
            }
            const l = Math.max(0.05, Math.min(0.95, (tone === "light" ? 0.75 : 0.32) + (c.hslLightness - 0.5) * 0.2));
            return Qt.hsla(c.hslHue, c.hslSaturation, l, 1);
        }

        Layout.fillWidth: true
        implicitHeight: colorColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: colorColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: colorRow.label
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                // Alterna entre as cores dinâmicas claras e escuras
                StyledRect {
                    id: toneChip

                    implicitWidth: toneRow.implicitWidth + Tokens.padding.large * 2
                    implicitHeight: toneRow.implicitHeight + Tokens.padding.small * 2
                    radius: implicitHeight / 2
                    color: Colours.palette.m3tertiaryContainer

                    StateLayer {
                        radius: toneChip.radius
                        color: Colours.palette.m3onTertiaryContainer
                        onClicked: {
                            colorRow.tone = colorRow.tone === "light" ? "dark" : "light";
                            if (colorRow.dynamicValues.includes(colorRow.currentRole))
                                root.setOption(colorRow.path, `${colorRow.currentRole}@${colorRow.tone}`);
                        }
                    }

                    Row {
                        id: toneRow

                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: colorRow.tone === "light" ? "light_mode" : "dark_mode"
                            color: Colours.palette.m3onTertiaryContainer
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: colorRow.tone === "light" ? Tr.tr("Claras") : Tr.tr("Escuras")
                            font: Tokens.font.body.small
                            color: Colours.palette.m3onTertiaryContainer
                        }
                    }
                }

                Repeater {
                    model: colorRow.dynamicLabels

                    delegate: StyledRect {
                        id: dynChip

                        required property string modelData
                        required property int index
                        readonly property string value: colorRow.dynamicValues[index]
                        readonly property bool selected: value === colorRow.currentRole

                        implicitWidth: dynRow.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: dynRow.implicitHeight + Tokens.padding.small * 2
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                        Behavior on radius {
                            Anim {}
                        }

                        StateLayer {
                            radius: dynChip.radius
                            color: dynChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            onClicked: root.setOption(colorRow.path, `${dynChip.value}@${colorRow.tone}`)
                        }

                        Row {
                            id: dynRow

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            StyledRect {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitWidth: 12
                                implicitHeight: 12
                                radius: 6
                                color: colorRow.dynamicColour(dynChip.value)
                                border.width: 1
                                border.color: Colours.palette.m3outline
                            }

                            StyledText {
                                text: dynChip.modelData
                                font: Tokens.font.body.small
                                color: dynChip.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                Flow {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: colorRow.presets

                        delegate: StyledRect {
                            id: swatch

                            required property string modelData
                            readonly property bool selected: modelData.toLowerCase() === colorRow.current.toLowerCase()

                            implicitWidth: 28
                            implicitHeight: 28
                            radius: selected ? Tokens.rounding.small : 14
                            color: modelData
                            border.width: selected ? 3 : 1
                            border.color: selected ? Colours.palette.m3onSurface : Colours.palette.m3outline

                            Behavior on radius {
                                Anim {}
                            }

                            StateLayer {
                                radius: swatch.radius
                                color: Colours.palette.m3onSurface
                                onClicked: root.setOption(colorRow.path, swatch.modelData)
                            }
                        }
                    }
                }

                StyledTextField {
                    Layout.preferredWidth: 120
                    Layout.alignment: Qt.AlignVCenter
                    verticalPadding: Tokens.padding.small
                    text: colorRow.current.startsWith("#") ? colorRow.current : ""
                    placeholderText: "#rrggbb"
                    maximumLength: 7
                    validate: /^#[0-9a-fA-F]{6}$/
                    emptyIsValid: false
                    onEditingFinished: {
                        if (valid)
                            root.setOption(colorRow.path, text.toLowerCase());
                    }
                }
            }
        }
    }

    // Grade 3×3 com as 9 posições fixas da tela
    component AnchorRow: ConnectedRect {
        id: anchorRow

        readonly property list<string> positions: ["topLeft", "top", "topRight", "left", "center", "right", "bottomLeft", "bottom", "bottomRight"]
        readonly property string current: root.opt(["anchor"], "topRight")

        Layout.fillWidth: true
        implicitHeight: anchorColumn.implicitHeight + Tokens.padding.medium * 2

        ColumnLayout {
            id: anchorColumn

            anchors.fill: parent
            anchors.margins: Tokens.padding.medium
            anchors.leftMargin: Tokens.padding.largeIncreased
            anchors.rightMargin: Tokens.padding.largeIncreased
            spacing: Tokens.spacing.small

            StyledText {
                Layout.fillWidth: true
                text: Tr.tr("Posição na tela")
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            // Proporção 16:9, como o monitor
            StyledRect {
                Layout.preferredWidth: 192
                Layout.preferredHeight: 108
                radius: Tokens.rounding.medium
                color: Colours.palette.m3surfaceContainerHighest

                Grid {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.small
                    columns: 3
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: anchorRow.positions

                        delegate: StyledRect {
                            id: cell

                            required property string modelData
                            readonly property bool selected: modelData === anchorRow.current

                            width: parent ? (parent.width - parent.spacing * 2) / 3 : 0
                            height: parent ? (parent.height - parent.spacing * 2) / 3 : 0
                            radius: selected ? Tokens.rounding.small : Tokens.rounding.extraSmall
                            color: selected ? Colours.palette.m3secondary : Colours.palette.m3secondaryContainer

                            Behavior on radius {
                                Anim {}
                            }

                            StateLayer {
                                radius: cell.radius
                                color: cell.selected ? Colours.palette.m3onSecondary : Colours.palette.m3onSecondaryContainer
                                onClicked: root.setOption(["anchor"], cell.modelData)
                            }
                        }
                    }
                }
            }
        }
    }

    component OptionToggle: ToggleRow {
        required property list<string> path
        property bool fallback: false

        Layout.fillWidth: true
        checked: root.opt(path, fallback)
        onToggled: root.setOption(path, checked)
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2


        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        OptionToggle {
            first: true
            path: ["enable"]
            fallback: true
            text: Tr.tr("Mostrar relógio")
        }

        OptionRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            path: ["placementStrategy"]
            values: ["free", "anchored", "leastBusy", "mostBusy"]
            labels: [Tr.tr("Arrastável"), Tr.tr("Fixo na tela"), Tr.tr("Área mais vazia do wallpaper"), Tr.tr("Área mais cheia do wallpaper")]
            label: Tr.tr("Posicionamento")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2
            visible: root.opt(["placementStrategy"], "leastBusy") === "anchored"

            AnchorRow {}

            StepperRow {
                Layout.fillWidth: true
                label: Tr.tr("Distância da borda")
                subtext: Tr.tr("Em pixels")
                from: 0
                to: 300
                stepSize: 4
                value: root.opt(["margin"], 48)
                onMoved: v => root.setOption(["margin"], Math.round(v))
            }
        }

        OptionRow {
            path: ["style"]
            values: ["caelestia", "cookie", "digital"]
            labels: [Tr.tr("Caelestia"), Tr.tr("Cookie (analógico)"), Tr.tr("Digital")]
            label: Tr.tr("Estilo")
        }

        RowButton {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            icon: "restart_alt"
            text: Tr.tr("Resetar posição")
            subtext: Tr.tr("Volta para o modo arrastável, no canto superior esquerdo")
            onClicked: {
                root.setOption(["placementStrategy"], "free");
                root.setOption(["x"], 120);
                root.setOption(["y"], 120);
            }
        }

        // Opções do estilo Caelestia (ficam no shell.json, em background.desktopClock)
        SectionHeader {
            text: Tr.tr("Caelestia")
            visible: root.opt(["style"], "cookie") === "caelestia"
        }

        // Só monta as opções do estilo escolhido, e aos poucos (fica abaixo da dobra): montar
        // os três de uma vez travava o clique na página por ~250 ms
        Loader {
            Layout.fillWidth: true
            asynchronous: true
            active: root.opt(["style"], "cookie") === "caelestia"
            visible: active

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.extraSmall / 2

                SliderRow {
                    first: true
                    Layout.fillWidth: true
                    label: Tr.tr("Escala")
                    configNode: root.targetConfig.background.desktopClock
                    propertyName: "scale"
                    value: (root.targetConfig.background.desktopClock.scale - 0.5) / 2.5
                    valueLabel: (0.5 + value * 2.5).toFixed(1) + "x"
                    onMoved: v => {
                        root.targetConfig.background.desktopClock.scale = 0.5 + v * 2.5;
                        root.targetConfig.save();
                    }
                }

                ToggleRow {
                    Layout.fillWidth: true
                    text: Tr.tr("Inverter cores")
                    subtext: Tr.tr("Inverter a cor do relógio com wallpaper claro")
                    configNode: root.targetConfig.background.desktopClock
                    propertyName: "invertColors"
                    checked: root.targetConfig.background.desktopClock.invertColors
                    onToggled: {
                        root.targetConfig.background.desktopClock.invertColors = checked;
                        root.targetConfig.save();
                    }
                }

                ToggleRow {
                    Layout.fillWidth: true
                    text: Tr.tr("Ativar fundo")
                    configNode: root.targetConfig.background.desktopClock.background
                    propertyName: "enabled"
                    checked: root.targetConfig.background.desktopClock.background.enabled
                    onToggled: {
                        root.targetConfig.background.desktopClock.background.enabled = checked;
                        root.targetConfig.save();
                    }
                }

                SliderRow {
                    Layout.fillWidth: true
                    label: Tr.tr("Opacidade do fundo")
                    configNode: root.targetConfig.background.desktopClock.background
                    propertyName: "opacity"
                    value: root.targetConfig.background.desktopClock.background.opacity
                    valueLabel: Math.round(value * 100) + "%"
                    onMoved: v => {
                        root.targetConfig.background.desktopClock.background.opacity = v;
                        root.targetConfig.save();
                    }
                    enabled: root.targetConfig.background.desktopClock.background.enabled
                }

                ToggleRow {
                    Layout.fillWidth: true
                    text: Tr.tr("Ativar sombra")
                    configNode: root.targetConfig.background.desktopClock.shadow
                    propertyName: "enabled"
                    checked: root.targetConfig.background.desktopClock.shadow.enabled
                    onToggled: {
                        root.targetConfig.background.desktopClock.shadow.enabled = checked;
                        root.targetConfig.save();
                    }
                }

                SliderRow {
                    Layout.fillWidth: true
                    label: Tr.tr("Opacidade da sombra")
                    configNode: root.targetConfig.background.desktopClock.shadow
                    propertyName: "opacity"
                    value: root.targetConfig.background.desktopClock.shadow.opacity
                    valueLabel: Math.round(value * 100) + "%"
                    onMoved: v => {
                        root.targetConfig.background.desktopClock.shadow.opacity = v;
                        root.targetConfig.save();
                    }
                    enabled: root.targetConfig.background.desktopClock.shadow.enabled
                }

                SliderRow {
                    last: true
                    Layout.fillWidth: true
                    label: Tr.tr("Desfoque da sombra")
                    configNode: root.targetConfig.background.desktopClock.shadow
                    propertyName: "blur"
                    value: root.targetConfig.background.desktopClock.shadow.blur / 2.0
                    valueLabel: (value * 2.0).toFixed(1)
                    onMoved: v => {
                        root.targetConfig.background.desktopClock.shadow.blur = v * 2.0;
                        root.targetConfig.save();
                    }
                    enabled: root.targetConfig.background.desktopClock.shadow.enabled
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Cookie")
            visible: root.opt(["style"], "cookie") === "cookie"
        }

        // Só monta as opções do estilo escolhido, e aos poucos (fica abaixo da dobra): montar
        // os três de uma vez travava o clique na página por ~250 ms
        Loader {
            Layout.fillWidth: true
            asynchronous: true
            active: root.opt(["style"], "cookie") === "cookie"
            visible: active

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.extraSmall / 2

                StepperRow {
                    first: true
                    Layout.fillWidth: true
                    label: Tr.tr("Lados do cookie")
                    subtext: Tr.tr("0 deixa o relógio redondo")
                    from: 0
                    to: 36
                    value: root.opt(["cookie", "sides"], 14)
                    onMoved: v => root.setOption(["cookie", "sides"], Math.round(v))
                }

                OptionRow {
                    path: ["cookie", "dialNumberStyle"]
                    values: ["full", "numbers", "dots", "none"]
                    labels: [Tr.tr("Completo"), Tr.tr("Números"), Tr.tr("Pontos"), Tr.tr("Nenhum")]
                    label: Tr.tr("Mostrador")
                }

                OptionRow {
                    path: ["cookie", "hourHandStyle"]
                    values: ["fill", "classic", "hollow", "hide"]
                    labels: [Tr.tr("Preenchido"), Tr.tr("Clássico"), Tr.tr("Vazado"), Tr.tr("Esconder")]
                    label: Tr.tr("Ponteiro das horas")
                }

                OptionRow {
                    path: ["cookie", "minuteHandStyle"]
                    values: ["medium", "classic", "thin", "bold", "hide"]
                    labels: [Tr.tr("Médio"), Tr.tr("Clássico"), Tr.tr("Fino"), Tr.tr("Grosso"), Tr.tr("Esconder")]
                    label: Tr.tr("Ponteiro dos minutos")
                }

                OptionRow {
                    path: ["cookie", "secondHandStyle"]
                    values: ["dot", "line", "classic", "hide"]
                    labels: [Tr.tr("Ponto"), Tr.tr("Linha"), Tr.tr("Clássico"), Tr.tr("Esconder")]
                    label: Tr.tr("Ponteiro dos segundos")
                }

                OptionRow {
                    path: ["cookie", "dateStyle"]
                    values: ["bubble", "border", "rect", "hide"]
                    labels: [Tr.tr("Bolha"), Tr.tr("Borda"), Tr.tr("Retângulo"), Tr.tr("Esconder")]
                    label: Tr.tr("Dados")
                }

                OptionToggle {
                    path: ["cookie", "dateInClock"]
                    fallback: true
                    text: Tr.tr("Data dentro do relógio")
                }

                OptionToggle {
                    path: ["cookie", "timeIndicators"]
                    fallback: true
                    text: Tr.tr("Indicadores de hora")
                }

                OptionToggle {
                    path: ["cookie", "hourMarks"]
                    text: Tr.tr("Marcas das horas")
                }

                OptionToggle {
                    path: ["cookie", "useSineCookie"]
                    text: Tr.tr("Bordas onduladas (senoide)")
                }

                OptionToggle {
                    path: ["cookie", "constantlyRotate"]
                    text: Tr.tr("Girar constantemente")
                }

                OptionToggle {
                    path: ["cookie", "shadow"]
                    fallback: true
                    text: Tr.tr("Sombra")
                }

                SliderRow {
                    last: true
                    Layout.fillWidth: true
                    enabled: root.opt(["cookie", "shadow"], true)
                    label: Tr.tr("Tamanho da sombra")
                    value: root.opt(["cookie", "shadowSize"], 8) / 32
                    valueLabel: Math.round(value * 32) + "px"
                    onMoved: v => root.setOption(["cookie", "shadowSize"], Math.round(v * 32))
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Digital")
            visible: root.opt(["style"], "cookie") === "digital"
        }

        // Só monta as opções do estilo escolhido, e aos poucos (fica abaixo da dobra): montar
        // os três de uma vez travava o clique na página por ~250 ms
        Loader {
            Layout.fillWidth: true
            asynchronous: true
            active: root.opt(["style"], "cookie") === "digital"
            visible: active

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.extraSmall / 2

                OptionToggle {
                    first: true
                    path: ["digital", "showDate"]
                    fallback: true
                    text: Tr.tr("Mostrar data")
                }

                OptionToggle {
                    path: ["digital", "vertical"]
                    text: Tr.tr("Vertical")
                }

                OptionToggle {
                    path: ["digital", "animateChange"]
                    fallback: true
                    text: Tr.tr("Animar troca de números")
                }

                ColorModeRow {}

                ColorSpecRow {
                    visible: root.opt(["digital", "colorMode"], "auto") === "solid"
                    path: ["digital", "solidColor"]
                    fallback: "primary@light"
                    label: Tr.tr("Cor")
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall / 2
                    visible: root.opt(["digital", "colorMode"], "auto") === "split"

                    ColorSpecRow {
                        path: ["digital", "split", "hours"]
                        fallback: "primary@light"
                        label: Tr.tr("Cor das horas")
                    }

                    ColorSpecRow {
                        path: ["digital", "split", "minutes"]
                        fallback: "tertiary@light"
                        label: Tr.tr("Cor dos minutos")
                    }

                    ColorSpecRow {
                        path: ["digital", "split", "date"]
                        label: Tr.tr("Cor da data")
                    }

                    ColorSpecRow {
                        path: ["digital", "split", "quote"]
                        label: Tr.tr("Cor da frase")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall / 2
                    visible: root.opt(["digital", "colorMode"], "auto") === "gradient"

                    ColorSpecRow {
                        path: ["digital", "gradient", "from"]
                        fallback: "primary@light"
                        label: Tr.tr("Degradê: cor inicial")
                    }

                    ColorSpecRow {
                        path: ["digital", "gradient", "to"]
                        fallback: "tertiary@light"
                        label: Tr.tr("Degradê: cor final")
                    }

                    OptionRow {
                        path: ["digital", "gradient", "direction"]
                        values: ["horizontal", "vertical", "diagonal"]
                        labels: [Tr.tr("Horizontal"), Tr.tr("Vertical"), Tr.tr("Diagonal")]
                        label: Tr.tr("Direção do degradê")
                    }
                }

                OptionRow {
                    path: ["digital", "font", "family"]
                    values: ["Google Sans Flex", "Nunito", "Rubik", "Space Grotesk", "JetBrainsMono Nerd Font", "Digital dream Fat"]
                    labels: [Tr.tr("Google Sans Flex"), Tr.tr("Nunito (arredondada)"), Tr.tr("Rubik"), Tr.tr("Space Grotesk"), Tr.tr("JetBrains Mono"), Tr.tr("Digital (LCD)")]
                    label: Tr.tr("Fonte")
                }

                OptionToggle {
                    path: ["digital", "font", "italic"]
                    text: Tr.tr("Itálico")
                }

                SliderRow {
                    Layout.fillWidth: true
                    label: Tr.tr("Tamanho da fonte")
                    value: (root.opt(["digital", "font", "size"], 90) - 40) / 160
                    valueLabel: Math.round(40 + value * 160) + "px"
                    onMoved: v => root.setOption(["digital", "font", "size"], Math.round(40 + v * 160))
                }

                SliderRow {
                    Layout.fillWidth: true
                    label: Tr.tr("Peso da fonte")
                    value: (root.opt(["digital", "font", "weight"], 350) - 100) / 800
                    valueLabel: Math.round(100 + value * 800)
                    onMoved: v => root.setOption(["digital", "font", "weight"], Math.round(100 + v * 800))
                }

                SliderRow {
                    Layout.fillWidth: true
                    visible: root.opt(["digital", "font", "family"], "Google Sans Flex").includes("Flex")
                    label: Tr.tr("Arredondamento")
                    value: root.opt(["digital", "font", "roundness"], 0) / 100
                    valueLabel: Math.round(value * 100) + "%"
                    onMoved: v => root.setOption(["digital", "font", "roundness"], Math.round(v * 100))
                }

                SliderRow {
                    Layout.fillWidth: true
                    visible: root.opt(["digital", "font", "family"], "Google Sans Flex").includes("Flex")
                    label: Tr.tr("Largura")
                    value: (root.opt(["digital", "font", "width"], 100) - 25) / 100
                    valueLabel: Math.round(25 + value * 100) + "%"
                    onMoved: v => root.setOption(["digital", "font", "width"], Math.round(25 + v * 100))
                }

                OptionRow {
                    last: root.opt(["digital", "shadowStyle"], "raised") === "none"
                    path: ["digital", "shadowStyle"]
                    values: ["raised", "soft", "outline", "none"]
                    labels: [Tr.tr("Dura"), Tr.tr("Suave (desfocada)"), Tr.tr("Contorno"), Tr.tr("Nenhuma")]
                    label: Tr.tr("Sombra")
                }

                ColumnLayout {
                    id: shadowOptions

                    readonly property string style: root.opt(["digital", "shadowStyle"], "raised")
                    readonly property bool hasOffset: style === "raised" || style === "soft"

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall / 2
                    visible: style !== "none"

                    ColorModeRow {
                        path: ["digital", "shadowColorMode"]
                        label: Tr.tr("Cor da sombra")
                        customModes: ["custom"]
                        customLabels: [Tr.tr("Personalizada")]
                        customIcons: ["palette"]
                    }

                    ColorSpecRow {
                        visible: root.opt(["digital", "shadowColorMode"], "auto") === "custom"
                        path: ["digital", "shadowColor"]
                        fallback: "#000000"
                        label: Tr.tr("Cor")
                    }

                    SliderRow {
                        Layout.fillWidth: true
                        label: Tr.tr("Intensidade")
                        value: root.opt(["digital", "shadowOpacity"], 0.7)
                        valueLabel: Math.round(value * 100) + "%"
                        onMoved: v => root.setOption(["digital", "shadowOpacity"], Math.round(v * 100) / 100)
                    }

                    SliderRow {
                        Layout.fillWidth: true
                        visible: shadowOptions.hasOffset
                        label: Tr.tr("Distância")
                        value: root.opt(["digital", "shadowDistance"], 3) / 24
                        valueLabel: Math.round(value * 24) + "px"
                        onMoved: v => root.setOption(["digital", "shadowDistance"], Math.round(v * 24))
                    }

                    DirectionRow {
                        visible: shadowOptions.hasOffset
                        path: ["digital", "shadowAngle"]
                        label: Tr.tr("Direção da sombra")
                    }

                    SliderRow {
                        Layout.fillWidth: true
                        visible: shadowOptions.style === "soft"
                        label: Tr.tr("Desfoque")
                        value: root.opt(["digital", "shadowSize"], 12) / 32
                        valueLabel: Math.round(value * 32) + "px"
                        onMoved: v => root.setOption(["digital", "shadowSize"], Math.round(v * 32))
                    }

                    SliderRow {
                        last: true
                        Layout.fillWidth: true
                        visible: shadowOptions.style === "soft"
                        label: Tr.tr("Espalhamento")
                        value: root.opt(["digital", "shadowSpread"], 0)
                        valueLabel: Math.round(value * 100) + "%"
                        onMoved: v => root.setOption(["digital", "shadowSpread"], Math.round(v * 100) / 100)
                    }
                }
            }
        }

        SectionHeader {
            text: Tr.tr("Frase")
        }

        OptionToggle {
            first: true
            path: ["quote", "enable"]
            text: Tr.tr("Mostrar frase junto ao relógio")
        }

        OptionToggle {
            path: ["quote", "background"]
            visible: root.opt(["style"], "cookie") === "digital"
            text: Tr.tr("Fundo arredondado (igual ao cookie)")
        }

        // O ícone só aparece na caixa (sempre no cookie e no Caelestia; no digital com o fundo ligado)
        QuoteIconRow {
            visible: root.opt(["style"], "cookie") !== "digital" || root.opt(["quote", "background"], false)
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: Tr.tr("Texto da frase")
            value: root.opt(["quote", "text"], "")
            placeholderText: Tr.tr("Escreva algo...")
            onEditingFinished: value => root.setOption(["quote", "text"], value)
        }
    }
}
