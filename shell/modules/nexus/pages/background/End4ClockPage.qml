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

// Relógio do end-4 (roda em ~/.config/quickshell/end4).
// Edita ~/.config/illogical-impulse/config.json, que o end4 observa e recarrega sozinho.
PageBase {
    id: root
    title: Tr.tr("Relógio end-4")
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
            text: Tr.tr("Mostrar relógio do end-4")
        }

        OptionRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            path: ["placementStrategy"]
            values: ["free", "leastBusy", "mostBusy"]
            labels: [Tr.tr("Arrastável"), Tr.tr("Área mais vazia do wallpaper"), Tr.tr("Área mais cheia do wallpaper")]
            label: Tr.tr("Posicionamento")
        }

        OptionRow {
            path: ["style"]
            values: ["cookie", "digital"]
            labels: [Tr.tr("Cookie (analógico)"), Tr.tr("Digital")]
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

        SectionHeader {
            text: Tr.tr("Cookie")
            visible: root.opt(["style"], "cookie") === "cookie"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2
            visible: root.opt(["style"], "cookie") === "cookie"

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

        SectionHeader {
            text: Tr.tr("Digital")
            visible: root.opt(["style"], "cookie") === "digital"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2
            visible: root.opt(["style"], "cookie") === "digital"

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

            OptionRow {
                path: ["digital", "colorMode"]
                values: ["auto", "light", "dark"]
                labels: [Tr.tr("Automático"), Tr.tr("Claro"), Tr.tr("Escuro")]
                label: Tr.tr("Cor do relógio")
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
                path: ["digital", "shadowStyle"]
                values: ["raised", "soft", "outline", "none"]
                labels: [Tr.tr("Leve (1px)"), Tr.tr("Suave (desfocada)"), Tr.tr("Contorno"), Tr.tr("Nenhuma")]
                label: Tr.tr("Sombra")
            }

            SliderRow {
                last: true
                Layout.fillWidth: true
                enabled: root.opt(["digital", "shadowStyle"], "raised") === "soft"
                label: Tr.tr("Tamanho da sombra")
                value: root.opt(["digital", "shadowSize"], 12) / 32
                valueLabel: Math.round(value * 32) + "px"
                onMoved: v => root.setOption(["digital", "shadowSize"], Math.round(v * 32))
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
