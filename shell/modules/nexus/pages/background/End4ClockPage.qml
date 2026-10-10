pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components.controls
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

    // Seletor de opções: values são os valores salvos, labels o texto exibido
    component OptionRow: SelectRow {
        id: optionRow

        required property list<string> path
        required property list<string> values
        required property list<string> labels
        property string fallback: values[0]

        property var items: []

        Layout.fillWidth: true
        menuItems: items
        active: items[values.indexOf(root.opt(path, fallback))] ?? null
        fallbackText: root.opt(path, fallback)
        onSelected: item => {
            const idx = items.indexOf(item);
            if (idx !== -1)
                root.setOption(path, values[idx]);
        }

        readonly property Instantiator menuInstantiator: Instantiator {
            model: optionRow.labels
            delegate: MenuItem {
                required property string modelData
                text: modelData
            }
            onObjectAdded: (index, object) => {
                const arr = optionRow.items.slice();
                arr[index] = object;
                optionRow.items = arr;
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
            subtext: qsTr("Arraste o relógio na área de trabalho para mudar a posição")
        }

        OptionRow {
            Layout.topMargin: Tokens.spacing.extraSmall / 2 - parent.spacing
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
            subtext: qsTr("Volta o relógio para o canto superior esquerdo")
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
                label: qsTr("Data")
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
                last: true
                path: ["cookie", "constantlyRotate"]
                text: qsTr("Girar constantemente")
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

            SliderRow {
                Layout.fillWidth: true
                label: qsTr("Tamanho da fonte")
                value: (root.opt(["digital", "font", "size"], 90) - 40) / 160
                valueLabel: Math.round(40 + value * 160) + "px"
                onMoved: v => root.setOption(["digital", "font", "size"], Math.round(40 + v * 160))
            }

            SliderRow {
                last: true
                Layout.fillWidth: true
                label: qsTr("Peso da fonte")
                value: (root.opt(["digital", "font", "weight"], 350) - 100) / 800
                valueLabel: Math.round(100 + value * 800)
                onMoved: v => root.setOption(["digital", "font", "weight"], Math.round(100 + v * 800))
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
