pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Bloqueio: o cartão do editor vira a prévia da tela de bloqueio (sem bloquear nada). Aqui:
// layout clássico ou livre, widgets do bloqueio, fundo (desfoque, zoom, saturação, brilho,
// forma) e o resto das opções da tela de bloqueio.
StyledFlickable {
    id: root

    required property Item painel

    readonly property bool comWallpaper: GlobalConfig.lock.useWallpaper
    readonly property int nWidgets: Widgets.instancias.filter(i => i.monitor === painel.monitor && Widgets.localDe(i) === "bloqueio").length

    readonly property var formas: [
        {
            v: -1,
            nome: Tr.tr("Nenhuma")
        },
        {
            v: MaterialShape.Circle,
            nome: Tr.tr("Círculo")
        },
        {
            v: MaterialShape.Square,
            nome: Tr.tr("Quadrado")
        },
        {
            v: MaterialShape.Pill,
            nome: Tr.tr("Pílula")
        },
        {
            v: MaterialShape.Diamond,
            nome: Tr.tr("Diamante")
        },
        {
            v: MaterialShape.ClamShell,
            nome: Tr.tr("Concha")
        },
        {
            v: MaterialShape.Pentagon,
            nome: Tr.tr("Pentágono")
        },
        {
            v: MaterialShape.Gem,
            nome: Tr.tr("Gema")
        },
        {
            v: MaterialShape.Clover4Leaf,
            nome: Tr.tr("Trevo")
        },
        {
            v: MaterialShape.SoftBurst,
            nome: Tr.tr("Explosão")
        },
        {
            v: MaterialShape.Cookie6Sided,
            nome: Tr.tr("Biscoito 6")
        },
        {
            v: MaterialShape.Cookie12Sided,
            nome: Tr.tr("Biscoito 12")
        }
    ]

    function salvar(): void {
        GlobalConfig.save();
    }

    // modo livre: põe os elementos que saíram do cartão (clima, fetch, mídia, recursos,
    // notificações) como widgets do bloqueio, nas laterais
    function porElementos(): void {
        const m = painel.monitor;
        const lista = [["blq_clima", 0.03, 0.05], ["blq_fetch", 0.03, 0.3], ["blq_midia", 0.03, 0.62], ["blq_recursos", 0.76, 0.05], ["blq_notificacoes", 0.76, 0.3]];
        Editor.camada = "bloqueio";
        Widgets.emLote(() => lista.forEach(e => Widgets.adicionar(e[0], m, e[1], e[2])));
        Bloqueio.elementosPostos = true;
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

        // aviso: o cartão ao lado é a prévia
        StyledRect {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            implicitHeight: aviso.implicitHeight + Tokens.padding.medium * 2
            radius: Tokens.rounding.large
            color: Colours.palette.m3secondaryContainer

            RowLayout {
                id: aviso

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                MaterialIcon {
                    text: "visibility"
                    color: Colours.palette.m3onSecondaryContainer
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Tr.tr("O cartão ao lado é a prévia da tela de bloqueio. Nada é bloqueado de verdade.")
                    color: Colours.palette.m3onSecondaryContainer
                    font: Tokens.font.body.small
                    wrapMode: Text.WordWrap
                }
            }
        }

        // ---- layout ----

        SectionHeader {
            first: true
            text: Tr.tr("Layout")
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            Repeater {
                model: [
                    {
                        id: "classico",
                        icone: "view_agenda",
                        nome: Tr.tr("Clássico"),
                        sub: Tr.tr("Tudo no cartão do meio")
                    },
                    {
                        id: "livre",
                        icone: "dashboard_customize",
                        nome: Tr.tr("Livre"),
                        sub: Tr.tr("Só a senha; o resto vira widget")
                    }
                ]

                StyledRect {
                    id: opLayout

                    required property var modelData
                    readonly property bool marcado: Bloqueio.layout === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 84
                    radius: Tokens.rounding.large
                    color: marcado ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                    Behavior on color {
                        CAnim {}
                    }

                    StateLayer {
                        color: opLayout.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        onClicked: Bloqueio.layout = opLayout.modelData.id
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Tokens.padding.medium
                        spacing: 2

                        MaterialIcon {
                            text: opLayout.modelData.icone
                            fill: opLayout.marcado ? 1 : 0
                            color: opLayout.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            text: opLayout.modelData.nome
                            color: opLayout.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.label.large
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: opLayout.modelData.sub
                            color: opLayout.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        // ---- widgets do bloqueio ----

        SectionHeader {
            text: Tr.tr("Widgets")
        }

        NavRow {
            first: true
            last: !(Bloqueio.livre && root.nWidgets === 0)
            icon: "widgets"
            text: root.nWidgets ? Tr.tr("%1 widgets no bloqueio").arg(root.nWidgets) : Tr.tr("Adicionar widgets")
            subtext: Tr.tr("Abre a galeria na camada do bloqueio; arraste no cartão")
            onClicked: {
                Editor.secao = "widgets";
                Editor.camada = "bloqueio";
            }
        }

        NavRow {
            visible: Bloqueio.livre && root.nWidgets === 0
            last: true
            icon: "auto_awesome_mosaic"
            text: Tr.tr("Pôr os elementos do cartão")
            subtext: Tr.tr("Clima, fetch, mídia, recursos e notificações nas laterais")
            onClicked: root.porElementos()
        }

        // ---- fundo ----

        RowLayout {
            Layout.fillWidth: true

            SectionHeader {
                Layout.fillWidth: true
                text: Tr.tr("Fundo")
            }

            IconTextButton {
                Layout.topMargin: Tokens.spacing.medium
                icon: "restart_alt"
                text: Tr.tr("Padrão")
                type: IconTextButton.Text
                onClicked: Bloqueio.padrao()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small
            spacing: Tokens.spacing.small

            Repeater {
                model: [
                    {
                        v: false,
                        icone: "screenshot_monitor",
                        nome: Tr.tr("A tela")
                    },
                    {
                        v: true,
                        icone: "wallpaper",
                        nome: Tr.tr("Wallpaper")
                    }
                ]

                StyledRect {
                    id: opFundo

                    required property var modelData
                    readonly property bool marcado: root.comWallpaper === modelData.v

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 48
                    radius: Tokens.rounding.full
                    color: marcado ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        radius: Tokens.rounding.full
                        color: opFundo.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        onClicked: {
                            GlobalConfig.lock.useWallpaper = opFundo.modelData.v;
                            root.salvar();
                        }
                    }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: opFundo.modelData.icone
                            fill: opFundo.marcado ? 1 : 0
                            color: opFundo.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            text: opFundo.modelData.nome
                            color: opFundo.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.label.large
                        }
                    }
                }
            }
        }

        SliderRow {
            first: true
            label: Tr.tr("Desfoque")
            valueLabel: Math.round(Bloqueio.desfoque * 100) + "%"
            value: Bloqueio.desfoque
            onMoved: v => Bloqueio.desfoque = Math.round(v * 100) / 100
        }

        SliderRow {
            label: Tr.tr("Zoom")
            valueLabel: Math.round(Bloqueio.zoom * 100) + "%"
            value: Bloqueio.zoom - 1
            onMoved: v => Bloqueio.zoom = Math.round((1 + v) * 100) / 100
        }

        SliderRow {
            label: Tr.tr("Saturação")
            valueLabel: (Bloqueio.saturacao > 0 ? "+" : "") + Math.round(Bloqueio.saturacao * 100) + "%"
            value: (Bloqueio.saturacao + 1) / 2
            onMoved: v => Bloqueio.saturacao = Math.round((v * 2 - 1) * 100) / 100
        }

        SliderRow {
            last: true
            label: Tr.tr("Brilho")
            valueLabel: (Bloqueio.brilho > 0 ? "+" : "") + Math.round(Bloqueio.brilho * 200) + "%"
            value: Bloqueio.brilho + 0.5
            onMoved: v => Bloqueio.brilho = Math.round((v - 0.5) * 100) / 100
        }

        // ---- forma ----

        SectionHeader {
            text: Tr.tr("Wallpaper numa forma")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 4
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            Repeater {
                model: root.formas

                StyledRect {
                    id: opForma

                    required property var modelData
                    readonly property bool marcada: Bloqueio.forma === modelData.v

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 76
                    radius: Tokens.rounding.large
                    color: marcada ? Colours.palette.m3secondaryContainer : Colours.palette.m3surfaceContainerHigh

                    Behavior on color {
                        CAnim {}
                    }

                    StateLayer {
                        color: opForma.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                        onClicked: Bloqueio.forma = opForma.modelData.v
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4

                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 32
                            implicitHeight: 32

                            MaterialShape {
                                anchors.fill: parent
                                visible: opForma.modelData.v >= 0
                                shape: Math.max(0, opForma.modelData.v)
                                color: opForma.marcada ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                            }

                            MaterialIcon {
                                anchors.centerIn: parent
                                visible: opForma.modelData.v < 0
                                text: "block"
                                color: opForma.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            }
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: opForma.modelData.nome
                            color: opForma.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.small
                        }
                    }
                }
            }
        }

        SliderRow {
            Layout.topMargin: Tokens.spacing.small
            visible: Bloqueio.forma >= 0
            first: true
            label: Tr.tr("Tamanho da forma")
            valueLabel: Math.round(Bloqueio.formaTamanho * 100) + "%"
            value: (Bloqueio.formaTamanho - 0.3) / 0.7
            onMoved: v => Bloqueio.formaTamanho = Math.round((0.3 + v * 0.7) * 100) / 100
        }

        ToggleRow {
            visible: Bloqueio.forma >= 0
            last: true
            text: Tr.tr("Fundo liso em volta")
            subtext: Tr.tr("A cor do tema em vez do wallpaper desfocado")
            checked: Bloqueio.formaFundo === "cor"
            onToggled: Bloqueio.formaFundo = checked ? "cor" : "desfocado"
        }

        // ---- o que aparece ----

        SectionHeader {
            text: Tr.tr("O que aparece")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Notificações")
            subtext: Tr.tr("Mostrar as notificações sem desbloquear")
            checked: !GlobalConfig.lock.hideNotifs
            onToggled: {
                GlobalConfig.lock.hideNotifs = !checked;
                root.salvar();
            }
        }

        ToggleRow {
            text: Tr.tr("Botões de energia")
            subtext: Tr.tr("Desligar, reiniciar e sair ao passar o mouse")
            checked: GlobalConfig.lock.enableSessionControls
            onToggled: {
                GlobalConfig.lock.enableSessionControls = checked;
                root.salvar();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Logo nas cores do tema")
            checked: GlobalConfig.lock.recolourLogo
            onToggled: {
                GlobalConfig.lock.recolourLogo = checked;
                root.salvar();
            }
        }

        // ---- tamanho do cartão (clássico) ----

        SectionHeader {
            visible: !Bloqueio.livre
            text: Tr.tr("Tamanho do cartão")
        }

        // altura e largura só gravam ao soltar: cada mudança do token refaz o layout inteiro da
        // prévia (clima, previsão, fetch) e do resto do shell; gravar a cada pixel do arraste
        // travava o shell
        SliderRow {
            id: altura

            property real arrastando: -1

            visible: !Bloqueio.livre
            first: true
            label: Tr.tr("Altura")
            valueLabel: Math.round((arrastando >= 0 ? arrastando : TokenConfig.sizes.lock.heightMult) * 100) + "%"
            value: arrastando >= 0 ? arrastando : TokenConfig.sizes.lock.heightMult
            onMoved: v => arrastando = v
            onReleased: v => {
                TokenConfig.sizes.lock.heightMult = Math.max(0.3, Math.round(v * 100) / 100);
                arrastando = -1;
            }
        }

        SliderRow {
            id: largura

            property real arrastando: -1

            visible: !Bloqueio.livre
            last: true
            label: Tr.tr("Largura")
            valueLabel: (1.0 + (arrastando >= 0 ? arrastando : (TokenConfig.sizes.lock.ratio - 1.0) / 1.5) * 1.5).toFixed(2)
            value: arrastando >= 0 ? arrastando : (TokenConfig.sizes.lock.ratio - 1.0) / 1.5
            onMoved: v => arrastando = v
            onReleased: v => {
                TokenConfig.sizes.lock.ratio = Math.round((1.0 + v * 1.5) * 100) / 100;
                arrastando = -1;
            }
        }

        // ---- comportamento ----

        SectionHeader {
            text: Tr.tr("Comportamento")
        }

        ToggleRow {
            first: true
            last: true
            text: Tr.tr("Bloquear ao ligar")
            subtext: Tr.tr("A sessão começa na tela de bloqueio")
            checked: GlobalConfig.lock.lockOnStartup
            onToggled: {
                GlobalConfig.lock.lockOnStartup = checked;
                root.salvar();
            }
        }

        NavRow {
            Layout.topMargin: Tokens.spacing.large
            first: true
            icon: "account_circle"
            text: Tr.tr("Foto de perfil")
            subtext: Tr.tr("Formato da foto (página do Painel)")
            onClicked: root.painel.abrirNexus(6, 1)
        }

        NavRow {
            last: true
            icon: "tune"
            text: Tr.tr("Mais medidas")
            subtext: Tr.tr("Largura do centro, previsão do tempo")
            onClicked: root.painel.abrirNexus(2, 4)
        }
    }
}
