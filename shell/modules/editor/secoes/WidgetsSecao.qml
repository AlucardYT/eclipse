pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

// Widgets: o catálogo (prévias ao vivo). Clicar põe no meio do cartão; arrastar leva o widget
// até onde for solto no cartão. No cartão: arrastar move, o canto muda o tamanho.
ColumnLayout {
    id: root

    required property Item painel

    property string categoria: ""
    readonly property string filtro: busca.text.trim().toLowerCase()
    readonly property var lista: Widgets.catalogo.filter(t => {
        if (filtro)
            return Tr.tr(t.nome).toLowerCase().includes(filtro) || t.nome.toLowerCase().includes(filtro) || (t.descricao ?? "").toLowerCase().includes(filtro) || (nomes[t.categoria] ?? "").toLowerCase().includes(filtro);
        return !categoria || t.categoria === categoria;
    })
    readonly property int naTela: Widgets.doMonitor(painel.monitor).length
    // widget selecionado nesta tela: o painel mostra a aparência dele no lugar do catálogo
    readonly property bool comSelecao: !!Widgets.selecionado && Widgets.instancias.some(i => i.id === Widgets.selecionado && i.monitor === painel.monitor)

    readonly property var nomes: ({
            Clock: Tr.tr("Relógios"),
            Date: Tr.tr("Calendário"),
            Weather: Tr.tr("Clima"),
            Media: Tr.tr("Mídia"),
            Lock: Tr.tr("Bloqueio"),
            System: Tr.tr("Botões rápidos"),
            Resources: Tr.tr("Recursos"),
            Utility: Tr.tr("Utilidades"),
            Photo: Tr.tr("Fotos"),
            Devices: Tr.tr("Aparelhos"),
            People: Tr.tr("Pessoas")
        })
    readonly property var icones: ({
            Clock: "schedule",
            Date: "calendar_month",
            Weather: "partly_cloudy_day",
            Media: "music_note",
            Lock: "lock",
            System: "toggle_on",
            Resources: "memory",
            Utility: "construction",
            Photo: "image",
            Devices: "devices",
            People: "group"
        })

    // arraste em andamento
    property var arrastado: null
    property Item fonteArraste: null
    property point posArraste
    property size tamanhoNatural
    readonly property bool arrastando: arrastado !== null
    // em cima do painel = cancela
    readonly property bool sobrePainel: arrastando && posArraste.x > painel.x

    function adicionarNoMeio(tipo: var, w: real, h: real): void {
        const W = painel.larguraTela, H = painel.alturaTela;
        const n = naTela % 6;
        Widgets.adicionar(tipo.id, painel.monitor, 0.5 - w / 2 / W + n * 0.02, 0.45 - h / 2 / H + n * 0.02);
    }

    function soltar(tipo: var, px: real, py: real): void {
        const W = painel.larguraTela, H = painel.alturaTela;
        const f = Editor.paraCartao(painel.monitor, W, H, px, py);
        Widgets.adicionar(tipo.id, painel.monitor, f.x - tamanhoNatural.width / 2 / W, f.y - tamanhoNatural.height / 2 / H);
    }

    spacing: Tokens.spacing.medium

    AparenciaWidget {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: root.comSelecao
    }

    // onde os widgets entram: área de trabalho ou tela de bloqueio
    StyledRect {
        id: seletorCamada

        Layout.fillWidth: true
        visible: !root.comSelecao
        implicitHeight: 44
        radius: Tokens.rounding.full
        color: Colours.palette.m3surfaceContainerHigh

        StyledRect {
            width: (seletorCamada.width - 8) / 2
            height: seletorCamada.height - 8
            y: 4
            x: Editor.camada === "bloqueio" ? seletorCamada.width / 2 : 4
            radius: Tokens.rounding.full
            color: Colours.palette.m3secondaryContainer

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
                        id: "mesa",
                        icone: "desktop_windows",
                        nome: Tr.tr("Área de trabalho")
                    },
                    {
                        id: "bloqueio",
                        icone: "lock",
                        nome: Tr.tr("Bloqueio")
                    }
                ]

                Item {
                    id: opCamada

                    required property var modelData
                    readonly property bool marcada: Editor.camada === modelData.id

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    StateLayer {
                        radius: Tokens.rounding.full
                        onClicked: Editor.camada = opCamada.modelData.id
                    }

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: opCamada.modelData.icone
                            fill: opCamada.marcada ? 1 : 0
                            color: opCamada.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        }

                        StyledText {
                            text: opCamada.modelData.nome
                            color: opCamada.marcada ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.label.large
                        }
                    }
                }
            }
        }
    }

    // grade: liga/desliga e, ligada, o tamanho da célula (colunas) e o espaço do ímã
    ColumnLayout {
        Layout.fillWidth: true
        visible: !root.comSelecao
        spacing: 2

        ToggleRow {
            first: true
            last: !Widgets.gradeAtiva
            text: Tr.tr("Encaixar na grade")
            subtext: Widgets.gradeAtiva ? Tr.tr("%1 colunas · célula de %2 px").arg(Widgets.gradeColunas).arg(Math.round(root.painel.larguraTela / Math.max(4, Widgets.gradeColunas))) : Tr.tr("Os widgets encaixam nos pontos")
            checked: Widgets.gradeAtiva
            onToggled: Widgets.definirGrade({
                    ativa: checked
                })
        }

        SliderRow {
            visible: Widgets.gradeAtiva
            label: Tr.tr("Tamanho da célula")
            valueLabel: Math.round(root.painel.larguraTela / Math.max(4, Widgets.gradeColunas)) + " px"
            // mais à direita = célula maior (menos colunas): 160 → 8 colunas
            value: (160 - Widgets.gradeColunas) / 152
            onMoved: v => Widgets.definirGrade({
                    colunas: Math.round(160 - v * 152)
                })
        }

        SliderRow {
            visible: Widgets.gradeAtiva
            last: true
            label: Tr.tr("Espaço do ímã")
            valueLabel: Math.round(Widgets.espacoIma) + " px"
            value: Widgets.espacoIma / 32
            onMoved: v => Widgets.definirGrade({
                    espaco: Math.round(v * 32)
                })
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: !root.comSelecao
        spacing: Tokens.spacing.small

        SearchBar {
            id: busca

            Layout.fillWidth: true
            placeholderText: Tr.tr("Buscar entre %1 widgets").arg(Widgets.catalogo.length)
        }

        StyledRect {
            implicitHeight: busca.implicitHeight
            implicitWidth: contagem.implicitWidth + Tokens.padding.large * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHigh

            StyledText {
                id: contagem

                anchors.centerIn: parent
                text: Tr.tr("%1 na tela").arg(root.naTela)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.large
            }
        }
    }

    // categorias: uma linha só que rola de lado (roda do mouse também)
    Flickable {
        id: faixaCategorias

        Layout.fillWidth: true
        implicitHeight: 34
        visible: !root.comSelecao
        opacity: root.filtro ? 0.4 : 1
        enabled: !root.filtro
        contentWidth: linhaCategorias.implicitWidth
        flickableDirection: Flickable.HorizontalFlick
        clip: true

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse
            onWheel: e => faixaCategorias.contentX = Math.max(0, Math.min(faixaCategorias.contentWidth - faixaCategorias.width, faixaCategorias.contentX - e.angleDelta.y / 2))
        }

        Row {
            id: linhaCategorias

            spacing: Tokens.spacing.small

        Repeater {
            // na camada Bloqueio a categoria do bloqueio vem primeiro
            model: Editor.camada === "bloqueio" ? ["", "Lock", ...Widgets.categorias.filter(c => c !== "Lock")] : ["", ...Widgets.categorias]

            StyledRect {
                id: chip

                required property string modelData
                readonly property bool marcado: root.categoria === modelData

                implicitHeight: 34
                implicitWidth: linhaChip.implicitWidth + Tokens.padding.medium * 2
                radius: Tokens.rounding.full
                color: marcado ? Colours.palette.m3secondaryContainer : "transparent"
                border.width: marcado ? 0 : 1
                border.color: Colours.palette.m3outlineVariant

                StateLayer {
                    onClicked: {
                        root.categoria = chip.modelData;
                        grade.rolarPara(grade.originY, false);
                    }
                }

                Row {
                    id: linhaChip

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData ? root.icones[chip.modelData] ?? "widgets" : "apps"
                        color: chip.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        fontStyle: Tokens.font.icon.small
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: chip.modelData ? (root.nomes[chip.modelData] ?? chip.modelData) : Tr.tr("Todos")
                        color: chip.marcado ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }
                }
            }
        }
        }
    }

    GridView {
        id: grade

        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: !root.comSelecao
        clip: true
        cellWidth: Math.floor(width / 2)
        cellHeight: Math.round(cellWidth * 0.95)
        // o arraste dos cartões é do DragHandler; a rolagem fica com a roda
        interactive: false
        // uma tela de folga para cima e para baixo: as prévias já estão prontas quando chegam
        cacheBuffer: Math.max(0, height)
        model: Editor.ativo ? root.lista : []
        bottomMargin: Tokens.padding.large

        // rolagem suave: a roda acumula um alvo e o contentY anda até ele
        property real alvoY: 0
        readonly property real maxY: Math.max(originY, contentHeight - height + originY + bottomMargin)

        function rolarPara(y: real, animar: bool): void {
            alvoY = Math.max(originY, Math.min(maxY, y));
            if (animar) {
                rolagem.to = alvoY;
                rolagem.restart();
            } else {
                rolagem.stop();
                contentY = alvoY;
            }
        }

        NumberAnimation {
            id: rolagem

            target: grade
            property: "contentY"
            duration: Math.round(220 * Sunrice.motion.spatialScale)
            easing.type: Easing.OutCubic
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            // roda do mouse: uma linha de cartões por entalhe (o Hyprland manda pixelDelta de ~15 px
            // também na roda, e usar ele deixava a rolagem lerda). Entalhe = angleDelta múltiplo de
            // 120 (o tipo do aparelho não serve: mouse virtual aparece como touchpad); touchpad segue o dedo
            onWheel: event => {
                const entalhe = event.angleDelta.y !== 0 && event.angleDelta.y % 120 === 0;
                if (!entalhe && event.pixelDelta.y !== 0)
                    return grade.rolarPara(grade.contentY - event.pixelDelta.y, false);
                const base = rolagem.running ? grade.alvoY : grade.contentY;
                grade.rolarPara(base - event.angleDelta.y / 120 * grade.cellHeight, true);
            }
        }

        delegate: Item {
            id: cartao

            required property var modelData

            width: grade.cellWidth
            height: grade.cellHeight

            StyledRect {
                anchors.fill: parent
                anchors.margins: Tokens.spacing.extraSmall
                radius: Tokens.rounding.large
                color: pairar.hovered ? Colours.palette.m3surfaceContainerHighest : Colours.palette.m3surfaceContainerHigh
                scale: tocar.pressed ? 0.97 : 1
                opacity: root.fonteArraste === palco ? 0.4 : 1

                Behavior on color {
                    CAnim {}
                }

                Behavior on scale {
                    Anim {}
                }

                StyledClippingRect {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: rotulos.top
                    anchors.margins: Tokens.padding.small
                    radius: Tokens.rounding.medium
                    color: Colours.palette.m3surfaceContainerLowest

                    Item {
                        id: palco

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small

                        Loader {
                            id: previa

                            // célula da grade (como na Moldura): o cartão ocupa a célula, o conteúdo encolhe se não couber
                            readonly property var celula: cartao.modelData.celula ?? null
                            readonly property real ajuste: celula && item ? Math.min(1, celula[0] / Math.max(1, item.implicitWidth), celula[1] / Math.max(1, item.implicitHeight)) : 1
                            readonly property real baseW: celula ? celula[0] : (item?.implicitWidth ?? 0)
                            readonly property real baseH: celula ? celula[1] : (item?.implicitHeight ?? 0)
                            readonly property real caber: item ? Math.min(1, palco.width / Math.max(1, baseW), palco.height / Math.max(1, baseH)) : 1

                            anchors.centerIn: parent
                            width: baseW / ajuste
                            height: baseH / ajuste
                            scale: caber * ajuste
                            asynchronous: true
                            enabled: false

                            Component.onCompleted: setSource(Qt.resolvedUrl(`../../widgets/tipos/${cartao.modelData.arquivo}`), {
                                isPreview: true
                            })
                        }

                        // a prévia vira foto parada (30 widgets ao vivo travavam a rolagem);
                        // com o mouse em cima volta a mexer
                        ShaderEffectSource {
                            id: foto

                            anchors.centerIn: parent
                            width: previa.width
                            height: previa.height
                            scale: previa.scale
                            sourceItem: previa.status === Loader.Ready ? previa : null
                            hideSource: true
                            live: pairar.hovered
                            smooth: true
                            textureSize: Qt.size(Math.ceil(previa.width * previa.scale * 2), Math.ceil(previa.height * previa.scale * 2))

                            Timer {
                                running: previa.status === Loader.Ready
                                interval: 450
                                onTriggered: foto.scheduleUpdate()
                            }
                        }

                        LoadingIndicator {
                            anchors.centerIn: parent
                            visible: previa.status === Loader.Loading
                            implicitSize: 28
                        }
                    }
                }

                RowLayout {
                    id: rotulos

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: Tokens.padding.small
                    anchors.leftMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.extraSmall

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr(cartao.modelData.nome)
                        font: Tokens.font.label.medium
                        elide: Text.ElideRight
                    }

                    // quantos deste já estão nesta tela
                    StyledRect {
                        readonly property int n: Widgets.doMonitor(root.painel.monitor).filter(i => i.tipo === cartao.modelData.id).length

                        visible: n > 0 && !pairar.hovered
                        implicitHeight: 20
                        implicitWidth: rotuloN.implicitWidth + 12
                        radius: 10
                        color: Colours.palette.m3primaryContainer

                        StyledText {
                            id: rotuloN

                            anchors.centerIn: parent
                            text: "×" + parent.n
                            color: Colours.palette.m3onPrimaryContainer
                            font: Tokens.font.label.small
                        }
                    }

                    MaterialIcon {
                        visible: pairar.hovered
                        text: "add_circle"
                        fill: 1
                        color: Colours.palette.m3primary
                        opacity: pairar.hovered ? 1 : 0

                        Behavior on opacity {
                            Anim {}
                        }
                    }
                }
            }

            HoverHandler {
                id: pairar

                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                id: tocar

                gesturePolicy: TapHandler.ReleaseWithinBounds
                onTapped: root.adicionarNoMeio(cartao.modelData, previa.item ? previa.baseW : 200, previa.item ? previa.baseH : 200)
            }

            DragHandler {
                id: puxar

                readonly property Item alvo: root.painel.fantasmaPai

                target: null
                dragThreshold: 8
                onActiveChanged: {
                    if (active) {
                        root.posArraste = alvo.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y);
                        root.tamanhoNatural = Qt.size(previa.item ? previa.baseW : 200, previa.item ? previa.baseH : 200);
                        root.fonteArraste = palco;
                        root.arrastado = cartao.modelData;
                    } else if (root.arrastado) {
                        const tipo = root.arrastado;
                        const cancelar = root.sobrePainel;
                        const p = root.posArraste;
                        root.arrastado = null;
                        root.fonteArraste = null;
                        if (!cancelar)
                            root.soltar(tipo, p.x, p.y);
                    }
                }
                onCentroidChanged: {
                    if (active)
                        root.posArraste = alvo.mapFromItem(null, centroid.scenePosition.x, centroid.scenePosition.y);
                }
            }
        }
    }

    // fantasma do arraste, na janela inteira do editor, no tamanho que o widget vai ter no cartão
    Item {
        id: fantasma

        readonly property real escala: root.painel.cartao.s

        parent: root.painel.fantasmaPai
        visible: root.arrastando
        width: root.tamanhoNatural.width * escala
        height: root.tamanhoNatural.height * escala
        x: root.posArraste.x - width / 2
        y: root.posArraste.y - height / 2
        opacity: root.sobrePainel ? 0.45 : 0.95
        z: 100

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: root.fonteArraste?.children[0] ?? null
            hideSource: false
            live: true
            smooth: true
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: -5
            color: "transparent"
            radius: Tokens.rounding.medium
            border.width: 2
            border.color: Colours.palette.m3primary
        }
    }
}
