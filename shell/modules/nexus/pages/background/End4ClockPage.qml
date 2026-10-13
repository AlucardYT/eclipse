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

// Relógio do end-4 (roda em ~/.config/quickshell/end4).
// Edita ~/.config/illogical-impulse/config.json, que o end4 observa e recarrega sozinho.
PageBase {
    id: root
    title: qsTr("Relógio end-4")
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
            text: qsTr("Geral")
        }

        OptionToggle {
            first: true
            path: ["enable"]
            fallback: true
            text: qsTr("Mostrar relógio do end-4")
        }

        OptionRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            path: ["placementStrategy"]
            values: ["free", "leastBusy", "mostBusy"]
            labels: [qsTr("Arrastável"), qsTr("Área mais vazia do wallpaper"), qsTr("Área mais cheia do wallpaper")]
            label: qsTr("Posicionamento")
        }

        OptionRow {
            path: ["style"]
            values: ["cookie", "digital"]
            labels: [qsTr("Cookie (analógico)"), qsTr("Digital")]
            label: qsTr("Estilo")
        }

        RowButton {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            icon: "restart_alt"
            text: qsTr("Resetar posição")
            subtext: qsTr("Volta para o modo arrastável, no canto superior esquerdo")
            onClicked: {
                root.setOption(["placementStrategy"], "free");
                root.setOption(["x"], 120);
                root.setOption(["y"], 120);
            }
        }

        SectionHeader {
            text: qsTr("Cookie")
            visible: root.opt(["style"], "cookie") === "cookie"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2
            visible: root.opt(["style"], "cookie") === "cookie"

            StepperRow {
                first: true
                Layout.fillWidth: true
                label: qsTr("Lados do cookie")
                subtext: qsTr("0 deixa o relógio redondo")
                from: 0
                to: 36
                value: root.opt(["cookie", "sides"], 14)
                onMoved: v => root.setOption(["cookie", "sides"], Math.round(v))
            }

            OptionRow {
                path: ["cookie", "dialNumberStyle"]
                values: ["full", "numbers", "dots", "none"]
                labels: [qsTr("Completo"), qsTr("Números"), qsTr("Pontos"), qsTr("Nenhum")]
                label: qsTr("Mostrador")
            }

            OptionRow {
                path: ["cookie", "hourHandStyle"]
                values: ["fill", "classic", "hollow", "hide"]
                labels: [qsTr("Preenchido"), qsTr("Clássico"), qsTr("Vazado"), qsTr("Esconder")]
                label: qsTr("Ponteiro das horas")
            }

            OptionRow {
                path: ["cookie", "minuteHandStyle"]
                values: ["medium", "classic", "thin", "bold", "hide"]
                labels: [qsTr("Médio"), qsTr("Clássico"), qsTr("Fino"), qsTr("Grosso"), qsTr("Esconder")]
                label: qsTr("Ponteiro dos minutos")
            }

            OptionRow {
                path: ["cookie", "secondHandStyle"]
                values: ["dot", "line", "classic", "hide"]
                labels: [qsTr("Ponto"), qsTr("Linha"), qsTr("Clássico"), qsTr("Esconder")]
                label: qsTr("Ponteiro dos segundos")
            }

            OptionRow {
                path: ["cookie", "dateStyle"]
                values: ["bubble", "border", "rect", "hide"]
                labels: [qsTr("Bolha"), qsTr("Borda"), qsTr("Retângulo"), qsTr("Esconder")]
                label: qsTr("Dados")
            }

            OptionToggle {
                path: ["cookie", "dateInClock"]
                fallback: true
                text: qsTr("Data dentro do relógio")
            }

            OptionToggle {
                path: ["cookie", "timeIndicators"]
                fallback: true
                text: qsTr("Indicadores de hora")
            }

            OptionToggle {
                path: ["cookie", "hourMarks"]
                text: qsTr("Marcas das horas")
            }

            OptionToggle {
                path: ["cookie", "useSineCookie"]
                text: qsTr("Bordas onduladas (senoide)")
            }

            OptionToggle {
                path: ["cookie", "constantlyRotate"]
                text: qsTr("Girar constantemente")
            }

            OptionToggle {
                path: ["cookie", "shadow"]
                fallback: true
                text: qsTr("Sombra")
            }

            SliderRow {
                last: true
                Layout.fillWidth: true
                enabled: root.opt(["cookie", "shadow"], true)
                label: qsTr("Tamanho da sombra")
                value: root.opt(["cookie", "shadowSize"], 8) / 32
                valueLabel: Math.round(value * 32) + "px"
                onMoved: v => root.setOption(["cookie", "shadowSize"], Math.round(v * 32))
            }
        }

        SectionHeader {
            text: qsTr("Digital")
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
                text: qsTr("Mostrar data")
            }

            OptionToggle {
                path: ["digital", "vertical"]
                text: qsTr("Vertical")
            }

            OptionToggle {
                path: ["digital", "animateChange"]
                fallback: true
                text: qsTr("Animar troca de números")
            }

            OptionRow {
                path: ["digital", "colorMode"]
                values: ["auto", "light", "dark"]
                labels: [qsTr("Automático"), qsTr("Claro"), qsTr("Escuro")]
                label: qsTr("Cor do relógio")
            }

            OptionRow {
                path: ["digital", "font", "family"]
                values: ["Google Sans Flex", "Nunito", "Rubik", "Space Grotesk", "JetBrainsMono Nerd Font", "Digital dream Fat"]
                labels: [qsTr("Google Sans Flex"), qsTr("Nunito (arredondada)"), qsTr("Rubik"), qsTr("Space Grotesk"), qsTr("JetBrains Mono"), qsTr("Digital (LCD)")]
                label: qsTr("Fonte")
            }

            OptionToggle {
                path: ["digital", "font", "italic"]
                text: qsTr("Itálico")
            }

            SliderRow {
                Layout.fillWidth: true
                label: qsTr("Tamanho da fonte")
                value: (root.opt(["digital", "font", "size"], 90) - 40) / 160
                valueLabel: Math.round(40 + value * 160) + "px"
                onMoved: v => root.setOption(["digital", "font", "size"], Math.round(40 + v * 160))
            }

            SliderRow {
                Layout.fillWidth: true
                label: qsTr("Peso da fonte")
                value: (root.opt(["digital", "font", "weight"], 350) - 100) / 800
                valueLabel: Math.round(100 + value * 800)
                onMoved: v => root.setOption(["digital", "font", "weight"], Math.round(100 + v * 800))
            }

            SliderRow {
                Layout.fillWidth: true
                visible: root.opt(["digital", "font", "family"], "Google Sans Flex").includes("Flex")
                label: qsTr("Arredondamento")
                value: root.opt(["digital", "font", "roundness"], 0) / 100
                valueLabel: Math.round(value * 100) + "%"
                onMoved: v => root.setOption(["digital", "font", "roundness"], Math.round(v * 100))
            }

            SliderRow {
                Layout.fillWidth: true
                visible: root.opt(["digital", "font", "family"], "Google Sans Flex").includes("Flex")
                label: qsTr("Largura")
                value: (root.opt(["digital", "font", "width"], 100) - 25) / 100
                valueLabel: Math.round(25 + value * 100) + "%"
                onMoved: v => root.setOption(["digital", "font", "width"], Math.round(25 + v * 100))
            }

            OptionRow {
                path: ["digital", "shadowStyle"]
                values: ["raised", "soft", "outline", "none"]
                labels: [qsTr("Leve (1px)"), qsTr("Suave (desfocada)"), qsTr("Contorno"), qsTr("Nenhuma")]
                label: qsTr("Sombra")
            }

            SliderRow {
                last: true
                Layout.fillWidth: true
                enabled: root.opt(["digital", "shadowStyle"], "raised") === "soft"
                label: qsTr("Tamanho da sombra")
                value: root.opt(["digital", "shadowSize"], 12) / 32
                valueLabel: Math.round(value * 32) + "px"
                onMoved: v => root.setOption(["digital", "shadowSize"], Math.round(v * 32))
            }
        }

        SectionHeader {
            text: qsTr("Frase")
        }

        OptionToggle {
            first: true
            path: ["quote", "enable"]
            text: qsTr("Mostrar frase junto ao relógio")
        }

        TextFieldRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
            last: true
            Layout.fillWidth: true
            label: qsTr("Texto da frase")
            value: root.opt(["quote", "text"], "")
            placeholderText: qsTr("Escreva algo...")
            onEditingFinished: value => root.setOption(["quote", "text"], value)
        }
    }
}
