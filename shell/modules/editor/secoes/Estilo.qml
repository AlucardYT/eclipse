pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.modules.launcher.services
import qs.i18n

// Estilo: presets (salvar e aplicar o visual inteiro), modo claro/escuro, paleta e variante.
StyledFlickable {
    id: root

    required property Item painel

    property bool salvando: false

    readonly property var variantes: [
        {
            nome: "tonalspot",
            rotulo: Tr.tr("Tonal Spot")
        },
        {
            nome: "vibrant",
            rotulo: Tr.tr("Vibrante")
        },
        {
            nome: "expressive",
            rotulo: Tr.tr("Expressivo")
        },
        {
            nome: "fidelity",
            rotulo: Tr.tr("Fidelidade")
        },
        {
            nome: "content",
            rotulo: Tr.tr("Conteúdo")
        },
        {
            nome: "fruitsalad",
            rotulo: Tr.tr("Salada de frutas")
        },
        {
            nome: "rainbow",
            rotulo: Tr.tr("Arco-íris")
        },
        {
            nome: "neutral",
            rotulo: Tr.tr("Neutro")
        },
        {
            nome: "monochrome",
            rotulo: Tr.tr("Monocromático")
        }
    ]

    // "x,y wxh" da área de trabalho (o cartão) em coordenadas globais, para a prévia do preset
    function regiaoCartao(): string {
        const tela = Quickshell.screens.find(s => s.name === painel.monitor);
        const g = painel.cartao;
        if (!tela || !g || g.p < 0.99)
            return "";
        const w = Math.round(painel.larguraTela * g.s), h = Math.round(painel.alturaTela * g.s);
        return `${Math.round(tela.x + g.x)},${Math.round(tela.y + g.y)} ${w}x${h}`;
    }

    function definirEsquema(args: var): void {
        Quickshell.execDetached(["eclipse", "scheme", "set", ...args]);
    }

    readonly property var nomesTemas: ({
            astra: "Astra",
            catppuccin: "Catppuccin",
            darkgreen: "Dark Green",
            dracula: "Dracula",
            eclipse: "Eclipse",
            everblush: "Everblush",
            everforest: "Everforest",
            gruvbox: "Gruvbox",
            nord: "Nord",
            oldworld: "Old World",
            onedark: "One Dark",
            rosepine: "Rosé Pine",
            shadotheme: "Shadotheme",
            solarized: "Solarized",
            tokyonight: "Tokyo Night"
        })
    readonly property bool dinamico: Colours.scheme === "dynamic"
    readonly property string nomeAtual: dinamico ? Tr.tr("Do wallpaper") : (nomesTemas[Colours.scheme] ?? Colours.scheme)
    readonly property string varianteAtual: variantes.find(v => v.nome === Colours.variant)?.rotulo ?? ""

    // um por tema (o sabor que combina com o modo atual, ou o primeiro)
    readonly property var temas: {
        const porNome = {};
        for (const s of Schemes.list) {
            if (s.name === "dynamic")
                continue;
            const claro = /light|latte|dawn|day/i.test(s.flavour);
            if (!porNome[s.name] || claro === Colours.currentLight && !porNome[s.name].combina)
                porNome[s.name] = {
                    s,
                    combina: claro === Colours.currentLight
                };
        }
        return Object.values(porNome).map(v => v.s);
    }

    function coresDe(s: var): var {
        return [s.colours?.primary, s.colours?.secondary, s.colours?.tertiary].map(c => c ? `#${String(c).replace("#", "")}` : "transparent");
    }

    contentHeight: coluna.implicitHeight + Tokens.padding.extraLarge
    clip: true
    flickableDirection: Flickable.VerticalFlick

    RodaSuave {
        alvo: root
    }

    ColumnLayout {
        id: coluna

        width: root.width
        spacing: Tokens.spacing.small

        // ---- o visual de agora: cores grandes, nome, modo e sorteio ----

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: atual.implicitHeight + Tokens.padding.large * 2
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surfaceContainerHigh

            ColumnLayout {
                id: atual

                anchors.fill: parent
                anchors.margins: Tokens.padding.large
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    Bolhas {
                        cores: [Colours.palette.m3primary, Colours.palette.m3secondary, Colours.palette.m3tertiary]
                        tamanho: 44
                        borda: Colours.palette.m3surfaceContainerHigh
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: root.nomeAtual
                            font: Tokens.font.title.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: (Colours.currentLight ? Tr.tr("Claro") : Tr.tr("Escuro")) + (root.dinamico && root.varianteAtual ? " · " + root.varianteAtual : "")
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }
                    }

                    IconButton {
                        icon: "casino"
                        type: IconButton.Tonal
                        onClicked: root.definirEsquema(["-r"])
                    }
                }

                // claro | escuro num seletor só
                StyledRect {
                    id: seletorModo

                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3surfaceContainer

                    StyledRect {
                        width: (seletorModo.width - 8) / 2
                        height: seletorModo.height - 8
                        y: 4
                        x: Colours.currentLight ? 4 : seletorModo.width / 2
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary

                        Behavior on x {
                            Anim {
                                type: Anim.DefaultSpatial
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 0

                        Repeater {
                            model: [
                                {
                                    modo: "light",
                                    icone: "light_mode",
                                    nome: Tr.tr("Claro")
                                },
                                {
                                    modo: "dark",
                                    icone: "dark_mode",
                                    nome: Tr.tr("Escuro")
                                }
                            ]

                            Item {
                                id: modo

                                required property var modelData
                                readonly property bool marcado: (modelData.modo === "light") === Colours.currentLight

                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    color: modo.marcado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                    onClicked: root.definirEsquema(["-m", modo.modelData.modo])
                                }

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: Tokens.spacing.small

                                    MaterialIcon {
                                        text: modo.modelData.icone
                                        fill: modo.marcado ? 1 : 0
                                        color: modo.marcado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                                    }

                                    StyledText {
                                        text: modo.modelData.nome
                                        color: modo.marcado ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                                        font: Tokens.font.label.large
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            implicitHeight: Tokens.spacing.small
        }

        // ---- presets ----

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small

            SectionHeader {
                first: true
                Layout.topMargin: 0
                Layout.bottomMargin: 0
                text: Tr.tr("Presets")
            }

            IconTextButton {
                visible: Presets.temAnterior
                icon: "undo"
                text: Tr.tr("Desfazer")
                type: IconTextButton.Text
                onClicked: Presets.desfazer()
            }

            IconTextButton {
                icon: root.salvando ? "close" : "add"
                text: root.salvando ? Tr.tr("Cancelar") : Tr.tr("Salvar")
                type: IconTextButton.Tonal
                onClicked: {
                    root.salvando = !root.salvando;
                    if (root.salvando)
                        Qt.callLater(() => nomePreset.forceActiveFocus());
                }
            }
        }

        // salvar: nome do preset novo
        RowLayout {
            Layout.fillWidth: true
            visible: root.salvando
            spacing: Tokens.spacing.small

            StyledTextField {
                id: nomePreset

                Layout.fillWidth: true
                placeholderText: Tr.tr("Nome do preset")
                onAccepted: botaoSalvar.clicked()
            }

            IconButton {
                id: botaoSalvar

                icon: "check"
                type: IconButton.Filled
                onClicked: {
                    Presets.salvar(nomePreset.text || Tr.tr("Meu visual"), root.regiaoCartao());
                    nomePreset.text = "";
                    root.salvando = false;
                }
            }
        }

        // os presets salvos: duas linhas que rolam para o lado
        Flickable {
            id: carrossel

            readonly property int linhas: Presets.visiveis.length > 2 ? 2 : 1
            readonly property real cartaoL: Math.round(width * 0.47)
            readonly property real cartaoA: Math.round(cartaoL * 0.75)

            Layout.fillWidth: true
            implicitHeight: Presets.visiveis.length ? linhas * (cartaoA + Tokens.spacing.small) : vazio.implicitHeight
            contentWidth: grade.width
            flickableDirection: Flickable.HorizontalFlick
            clip: true

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse
                onWheel: e => carrossel.contentX = Math.max(0, Math.min(carrossel.contentWidth - carrossel.width, carrossel.contentX - e.angleDelta.y))
            }

            Grid {
                id: grade

                flow: Grid.TopToBottom
                rows: carrossel.linhas
                spacing: Tokens.spacing.small

                Repeater {
                    model: Presets.visiveis

                    CartaoPreset {
                        required property var modelData

                        preset: modelData
                        width: carrossel.cartaoL
                        height: carrossel.cartaoA
                        regiao: root.regiaoCartao()
                    }
                }
            }

            StyledText {
                id: vazio

                width: carrossel.width
                visible: !Presets.visiveis.length
                text: Tr.tr("Nenhum preset ainda. Deixe tudo do seu jeito e toque em Salvar: o preset guarda wallpaper, cores, widgets, barra e dock.")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
                wrapMode: Text.WordWrap
                topPadding: Tokens.padding.small
                bottomPadding: Tokens.padding.small
            }
        }

        // ---- cores do wallpaper (com as variantes) ----

        SectionHeader {
            text: Tr.tr("Cores do wallpaper")
        }

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: blocoDin.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.large
            color: root.dinamico ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

            Behavior on color {
                CAnim {}
            }

            ColumnLayout {
                id: blocoDin

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                Item {
                    Layout.fillWidth: true
                    implicitHeight: linhaDin.implicitHeight

                    StateLayer {
                        anchors.margins: -Tokens.padding.small
                        radius: Tokens.rounding.medium
                        onClicked: root.definirEsquema(["-n", "dynamic"])
                    }

                    RowLayout {
                        id: linhaDin

                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            text: "wallpaper"
                            color: root.dinamico ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.medium
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                text: root.dinamico ? Tr.tr("Seguindo o wallpaper") : Tr.tr("Usar as cores do wallpaper")
                                color: root.dinamico ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                                font: Tokens.font.label.large
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Tr.tr("Muda junto quando o papel de parede muda")
                                color: root.dinamico ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.small
                                wrapMode: Text.WordWrap
                            }
                        }

                        MaterialIcon {
                            visible: root.dinamico
                            text: "check_circle"
                            fill: 1
                            color: Colours.palette.m3primary
                        }
                    }
                }

                // variantes: chips numa linha que rola de lado
                Flickable {
                    id: chips

                    Layout.fillWidth: true
                    implicitHeight: 36
                    visible: root.dinamico
                    contentWidth: linhaChips.implicitWidth
                    flickableDirection: Flickable.HorizontalFlick
                    clip: true

                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse
                        onWheel: e => chips.contentX = Math.max(0, Math.min(chips.contentWidth - chips.width, chips.contentX - e.angleDelta.y / 2))
                    }

                    Row {
                        id: linhaChips

                        spacing: Tokens.spacing.small

                        Repeater {
                            model: root.variantes

                            StyledRect {
                                id: chip

                                required property var modelData
                                readonly property bool marcado: Colours.variant === modelData.nome

                                implicitHeight: 36
                                implicitWidth: rotuloChip.implicitWidth + Tokens.padding.large * 2
                                radius: Tokens.rounding.full
                                color: marcado ? Colours.palette.m3primary : "transparent"
                                border.width: marcado ? 0 : 1
                                border.color: Qt.alpha(Colours.palette.m3onSecondaryContainer, 0.3)

                                StateLayer {
                                    radius: Tokens.rounding.full
                                    onClicked: root.definirEsquema(["-v", chip.modelData.nome])
                                }

                                StyledText {
                                    id: rotuloChip

                                    anchors.centerIn: parent
                                    text: chip.modelData.rotulo
                                    color: chip.marcado ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                                    font: Tokens.font.label.large
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- temas prontos ----

        SectionHeader {
            text: Tr.tr("Temas")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.temas

                Tema {
                    required property var modelData

                    nome: root.nomesTemas[modelData.name] ?? modelData.name
                    cores: root.coresDe(modelData)
                    fundo: modelData.colours?.surface ? `#${String(modelData.colours.surface).replace("#", "")}` : Colours.palette.m3surfaceContainerLowest
                    marcada: Colours.scheme === modelData.name
                    onEscolhida: root.definirEsquema(["-n", modelData.name, "-f", modelData.flavour])
                }
            }
        }

        // ---- aparência ----

        SectionHeader {
            text: Tr.tr("Aparência")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Transparência")
            subtext: Tr.tr("Painéis translúcidos com desfoque")
            checked: GlobalConfig.appearance.transparency.enabled
            onToggled: {
                GlobalConfig.appearance.transparency.enabled = checked;
                GlobalConfig.save();
            }
        }

        SliderRow {
            visible: GlobalConfig.appearance.transparency.enabled
            label: Tr.tr("Opacidade dos painéis")
            valueLabel: Math.round(value * 100) + "%"
            value: GlobalConfig.appearance.transparency.base
            onMoved: v => {
                GlobalConfig.appearance.transparency.base = v;
                GlobalConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Preto total")
            subtext: Tr.tr("Fundo dos painéis preto, para telas OLED")
            checked: GlobalConfig.appearance.pitchBlack
            onToggled: {
                GlobalConfig.appearance.pitchBlack = checked;
                GlobalConfig.save();
            }
        }

        NavRow {
            last: true
            icon: "tune"
            text: Tr.tr("Mais opções de aparência")
            subtext: Tr.tr("Decodificador de vídeo, ilhas, transparência das camadas")
            onClicked: root.painel.abrirNexus(0, 0)
        }
    }

    // ---- componentes ----

    component Bolhas: Item {
        id: bolhas

        property var cores: []
        property real tamanho: 36
        property color borda

        implicitWidth: tamanho + (cores.length - 1) * tamanho * 0.32
        implicitHeight: tamanho

        Repeater {
            model: bolhas.cores

            Rectangle {
                required property var modelData
                required property int index

                x: index * bolhas.tamanho * 0.32
                width: bolhas.tamanho
                height: bolhas.tamanho
                radius: bolhas.tamanho / 2
                color: modelData
                border.width: 2
                border.color: bolhas.borda
                z: 3 - index

                Behavior on color {
                    CAnim {}
                }
            }
        }
    }

    // um tema: amostra com o fundo do tema e as três cores, nome inteiro embaixo
    component Tema: StyledRect {
        id: tema

        property string nome
        property var cores: []
        property color fundo
        property bool marcada

        signal escolhida

        Layout.fillWidth: true
        implicitHeight: 96
        radius: marcada ? Tokens.rounding.extraLarge : Tokens.rounding.large
        color: marcada ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on radius {
            Anim {}
        }

        StateLayer {
            radius: tema.radius
            onClicked: tema.escolhida()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Tokens.padding.small
            spacing: Tokens.spacing.extraSmall

            StyledRect {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Tokens.rounding.medium
                color: tema.fundo

                Row {
                    anchors.centerIn: parent
                    spacing: 4

                    Repeater {
                        model: tema.cores

                        Rectangle {
                            required property var modelData
                            required property int index

                            width: index === 0 ? 26 : 14
                            height: 14
                            radius: 7
                            color: modelData
                        }
                    }
                }

                MaterialIcon {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 4
                    visible: tema.marcada
                    text: "check_circle"
                    fill: 1
                    color: Colours.palette.m3primary
                    fontStyle: Tokens.font.icon.small
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: tema.nome
                horizontalAlignment: Text.AlignHCenter
                color: tema.marcada ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.medium
                fontSizeMode: Text.HorizontalFit
                minimumPointSize: 7
            }
        }
    }
}
