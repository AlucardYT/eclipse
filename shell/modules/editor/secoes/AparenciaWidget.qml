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
import qs.i18n

// O widget selecionado no cartão: tamanho, opacidade, fundo desfocado, cor e sombra
// (opcoes.aparencia da instância, aplicada em modules/widgets/Moldura.qml).
StyledFlickable {
    id: root

    readonly property string id_: Widgets.selecionado
    readonly property var instancia: Widgets.instancias.find(i => i.id === id_) ?? null
    readonly property var tipo: instancia ? Widgets.porTipo[instancia.tipo] : null
    readonly property var ap: instancia?.opcoes?.aparencia ?? ({})

    readonly property var cores: [
        {
            id: "",
            nome: Tr.tr("Original"),
            cor: "transparent"
        },
        {
            id: "primaria",
            nome: Tr.tr("Primary"),
            cor: Colours.palette.m3primary
        },
        {
            id: "secundaria",
            nome: Tr.tr("Secondary"),
            cor: Colours.palette.m3secondary
        },
        {
            id: "terciaria",
            nome: Tr.tr("Tertiary"),
            cor: Colours.palette.m3tertiary
        },
        {
            id: "branco",
            nome: Tr.tr("White"),
            cor: "#ffffff"
        },
        {
            id: "preto",
            nome: Tr.tr("Black"),
            cor: "#101010"
        }
    ]

    // com vários selecionados, tudo vale para todos (um passo só no desfazer)
    readonly property var ids: Widgets.alvos(id_)
    function paraTodos(fn: var): void {
        const l = ids;
        if (l.length === 1)
            fn(l[0]);
        else
            Widgets.emLote(() => l.forEach(fn));
    }
    function definir(campos: var): void {
        if (ids.length === 1)
            return Widgets.definirAparencia(id_, campos);
        // o arraste dos sliders chama muitas vezes: junta por chave como num widget só
        Widgets._guardar(`aparencia:${ids.join(",")}:${Object.keys(campos).join(",")}`);
        Widgets._lote = true;
        ids.forEach(i => Widgets.definirAparencia(i, campos));
        Widgets._lote = false;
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
        spacing: Tokens.spacing.extraSmall / 2

        // cabeçalho: nome e ações
        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            spacing: Tokens.spacing.small

            IconButton {
                icon: "arrow_back"
                type: IconButton.Tonal
                onClicked: Widgets.selecionado = ""
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.ids.length > 1 ? Tr.tr("%1 widgets").arg(root.ids.length) : root.tipo ? Tr.tr(root.tipo.nome) : ""
                    font: Tokens.font.title.medium
                    elide: Text.ElideRight
                }

                StyledText {
                    text: root.ids.length > 1 ? Tr.tr("Changes apply to all") : Tr.tr("Selected widget")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.label.medium
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            columns: 4
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Acao {
                icone: "content_copy"
                texto: Tr.tr("Duplicate")
                onClicado: root.paraTodos(i => Widgets.duplicar(i))
            }

            Acao {
                icone: "flip_to_front"
                texto: Tr.tr("Bring to front")
                onClicado: root.paraTodos(i => Widgets.paraFrente(i))
            }

            Acao {
                icone: "flip_to_back"
                texto: Tr.tr("Send to back")
                onClicado: root.paraTodos(i => Widgets.paraTras(i))
            }

            Acao {
                icone: (root.ap.travado ?? false) ? "lock" : "lock_open"
                texto: (root.ap.travado ?? false) ? Tr.tr("Locked") : Tr.trCtx("Lock", "widget")
                marcada: root.ap.travado ?? false
                onClicado: root.definir({
                        travado: !(root.ap.travado ?? false)
                    })
            }

            Acao {
                icone: "contrast"
                texto: (root.ap.invertido ?? false) ? Tr.tr("Normal") : Tr.tr("Invert")
                marcada: root.ap.invertido ?? false
                onClicado: root.definir({
                        invertido: !(root.ap.invertido ?? false)
                    })
            }

            Acao {
                icone: root.ap.fundo === "nenhum" ? "layers_clear" : "layers"
                texto: root.ap.fundo === "nenhum" ? Tr.tr("No background") : Tr.trCtx("Background", "widget fill")
                marcada: root.ap.fundo === "nenhum"
                onClicado: root.definir({
                        fundo: root.ap.fundo === "nenhum" ? "padrao" : "nenhum"
                    })
            }

            Acao {
                icone: "fit_screen"
                texto: Tr.tr("Original")
                onClicado: root.paraTodos(i => Widgets.tamanhoOriginal(i))
            }

            Acao {
                icone: "delete"
                texto: Tr.tr("Remove")
                erro: true
                onClicado: root.paraTodos(i => Widgets.remover(i))
            }
        }

        // vários selecionados: alinhar e distribuir
        SectionHeader {
            first: true
            visible: root.ids.length > 1
            text: Tr.tr("Align")
        }

        StyledRect {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.large
            visible: root.ids.length > 1
            implicitHeight: 56
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHigh

            RowLayout {
                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: [
                        {
                            i: "align_horizontal_left",
                            m: "esquerda"
                        },
                        {
                            i: "align_horizontal_center",
                            m: "centroH"
                        },
                        {
                            i: "align_horizontal_right",
                            m: "direita"
                        },
                        {
                            i: "align_vertical_top",
                            m: "topo"
                        },
                        {
                            i: "align_vertical_center",
                            m: "centroV"
                        },
                        {
                            i: "align_vertical_bottom",
                            m: "base"
                        },
                        {
                            i: "horizontal_distribute",
                            m: "dx"
                        },
                        {
                            i: "vertical_distribute",
                            m: "dy"
                        }
                    ]

                    IconButton {
                        required property var modelData

                        icon: modelData.i
                        type: IconButton.Text
                        disabled: (modelData.m === "dx" || modelData.m === "dy") && root.ids.length < 3
                        onClicked: {
                            if (modelData.m === "dx")
                                Widgets.distribuir(root.ids, "x");
                            else if (modelData.m === "dy")
                                Widgets.distribuir(root.ids, "y");
                            else
                                Widgets.alinhar(root.ids, modelData.m);
                        }
                    }
                }
            }
        }

        // relógio end-4/Caelestia e letras: as opções completas (cores, cookie, digital, frase,
        // fonte, sombra…) ficam na página do Nexus de cada um; a posição é a do widget
        IconTextButton {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            visible: !!root.tipo?.nexus
            inactiveColour: Colours.palette.m3primaryContainer
            inactiveOnColour: Colours.palette.m3onPrimaryContainer
            verticalPadding: Tokens.padding.small
            text: Tr.tr("Colors, style, text…")
            icon: "tune"
            onClicked: {
                const n = root.tipo.nexus;
                Quickshell.execDetached(["qs", "-c", "eclipse", "ipc", "call", "nexus", "openPage", String(n[0]), String(n[1])]);
            }
        }

        // tamanho e opacidade
        SliderRow {
            first: true
            label: Tr.tr("Size")
            valueLabel: Math.round((root.instancia?.escala ?? 1) * 100) + "%"
            value: ((root.instancia?.escala ?? 1) - 0.4) / 2.6
            onMoved: v => {
                const e = Math.round((0.4 + v * 2.6) * 20) / 20;
                if (root.ids.length === 1)
                    return Widgets.escalar(root.id_, e, 0.5, 0.5);
                Widgets._guardar("escalar:" + root.ids.join(","));
                Widgets._lote = true;
                root.ids.forEach(i => Widgets.escalar(i, e, 0.5, 0.5));
                Widgets._lote = false;
            }
        }

        SliderRow {
            last: true
            label: Tr.tr("Opacity")
            valueLabel: Math.round((root.ap.opacidade ?? 1) * 100) + "%"
            value: ((root.ap.opacidade ?? 1) - 0.15) / 0.85
            onMoved: v => root.definir({
                    opacidade: Math.round((0.15 + v * 0.85) * 100) / 100
                })
        }

        // fundo
        SectionHeader {
            text: Tr.trCtx("Background", "widget fill")
        }

        ToggleRow {
            first: true
            last: !(root.ap.desfoque ?? false)
            text: Tr.tr("System glass")
            subtext: Tr.tr("Same color, transparency and blur as the dock and panels")
            checked: root.ap.desfoque ?? false
            onToggled: root.definir({
                    desfoque: checked
                })
        }

        SliderRow {
            visible: root.ap.desfoque ?? false
            last: true
            label: Tr.tr("Rounding")
            valueLabel: Math.round(root.ap.raio ?? Tokens.rounding.large) + " px"
            value: (root.ap.raio ?? Tokens.rounding.large) / 64
            onMoved: v => root.definir({
                    raio: Math.round(v * 64)
                })
        }

        // cor
        SectionHeader {
            text: Tr.tr("Color")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.cores

                StyledRect {
                    id: opcaoCor

                    required property var modelData
                    readonly property bool marcada: (root.ap.cor ?? "") === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 44
                    radius: Tokens.rounding.full
                    color: marcada ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        onClicked: root.definir({
                                cor: opcaoCor.modelData.id
                            })
                    }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Rectangle {
                            implicitWidth: 14
                            implicitHeight: 14
                            radius: 7
                            color: opcaoCor.modelData.cor
                            border.width: 1
                            border.color: Colours.palette.m3outline

                            // "original": um risco na diagonal
                            Rectangle {
                                anchors.centerIn: parent
                                visible: opcaoCor.modelData.id === ""
                                width: 2
                                height: 16
                                rotation: 45
                                color: Colours.palette.m3onSurfaceVariant
                            }
                        }

                        StyledText {
                            text: opcaoCor.modelData.nome
                            color: opcaoCor.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.label.small
                        }
                    }
                }
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.small
            visible: (root.ap.cor ?? "") !== ""
            first: true
            last: true
            label: Tr.tr("Color intensity")
            valueLabel: Math.round((root.ap.intensidade ?? 0.8) * 100) + "%"
            value: root.ap.intensidade ?? 0.8
            onMoved: v => root.definir({
                    intensidade: Math.round(v * 100) / 100
                })
        }

        // mais
        SectionHeader {
            text: Tr.tr("More")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Shadow")
            checked: root.ap.sombra ?? false
            onToggled: root.definir({
                    sombra: checked
                })
        }

        ToggleRow {
            last: true
            text: Tr.tr("Invert light/dark")
            subtext: Tr.tr("Light widget on dark theme, dark on light")
            checked: root.ap.invertido ?? false
            onToggled: root.definir({
                    invertido: checked
                })
        }

        TextButton {
            Layout.topMargin: Tokens.spacing.large
            Layout.alignment: Qt.AlignHCenter
            text: Tr.tr("Reset appearance")
            type: TextButton.Text
            onClicked: {
                // sem a chave "aparencia" (undefined some ao gravar o JSON)
                Widgets.definirOpcao(root.id_, "aparencia", undefined);
            }
        }
    }

    component Acao: StyledRect {
        id: acao

        property string icone
        property string texto
        property bool erro
        property bool marcada

        signal clicado

        Layout.fillWidth: true
        implicitHeight: 64
        radius: Tokens.rounding.large
        color: erro ? Colours.palette.m3errorContainer : marcada ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on color {
            CAnim {}
        }

        StateLayer {
            color: acao.erro ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSurface
            onClicked: acao.clicado()
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 2

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: acao.icone
                color: acao.erro ? Colours.palette.m3onErrorContainer : acao.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                fill: acao.marcada ? 1 : 0
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: acao.texto
                color: acao.erro ? Colours.palette.m3onErrorContainer : Colours.palette.m3onSurface
                font: Tokens.font.label.small
            }
        }
    }
}
