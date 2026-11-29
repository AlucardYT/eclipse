pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Quickshell
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import qs.modules.widgets.ii as IIWCS

// Um widget colocado na área de trabalho: carrega o tipo (modules/widgets/tipos/…), põe na
// posição e no tamanho guardados e, no modo de edição, deixa arrastar, redimensionar,
// duplicar e tirar. Posições encaixam numa grade de 10 px.
Item {
    id: root

    required property string idInstancia
    // a instância atual (a lista é trocada a cada mudança; a moldura fica e só lê a nova).
    // Guarda a última para não quebrar no instante em que ela sai da lista
    readonly property var atual: Widgets.instancias.find(i => i.id === idInstancia) ?? null
    property var ultima: atual ?? ({
            id: idInstancia,
            tipo: ""
        })
    readonly property var instancia: atual ?? ultima
    // mudança só de tamanho não desliza (o centro fica parado e o slider do editor anda junto)
    property real escalaAnterior: 1
    onAtualChanged: {
        const soEscala = atual && (atual.escala ?? 1) !== escalaAnterior;
        if (atual) {
            ultima = atual;
            escalaAnterior = atual.escala ?? 1;
        }
        if (pronto && !soEscala)
            deslizar();
    }
    // deslocamento do paralaxe (Camada.qml), preso a 16 px das bordas da tela
    property real paraDx: 0
    property real paraDy: 0
    readonly property real offX: paraDx === 0 ? 0 : Math.max(16 - baseX, Math.min(larguraTela - 16 - baseX - width, paraDx))
    readonly property real offY: paraDy === 0 ? 0 : Math.max(16 - baseY, Math.min(alturaTela - 16 - baseY - height, paraDy))
    readonly property real baseX: instancia.x * larguraTela
    readonly property real baseY: instancia.y * alturaTela
    property bool editando
    property bool pausado
    // na tela de bloqueio só os de mídia recebem clique (nada abre atrás do bloqueio)
    property bool interativo: true
    property real larguraTela
    property real alturaTela
    // escala do cartão do editor: os controles ficam no tamanho normal mesmo encolhidos
    property real escalaCartao: 1

    readonly property var tipo: Widgets.porTipo[instancia.tipo]
    readonly property bool selecionado: editando && Widgets.selecionado === instancia.id
    readonly property bool naSelecao: editando && Widgets.selecao.includes(instancia.id)
    // outro widget da seleção está sendo arrastado: este anda junto
    readonly property bool levado: naSelecao && Widgets.arrasteOrigem !== "" && Widgets.arrasteOrigem !== instancia.id
    readonly property real escala: arrastandoTamanho ? escalaAoVivo : (instancia.escala ?? 1)
    // célula da grade do ii (catálogo "celula": [w, h] em px: 240 = 1, 492 = 2, 120 = meia): o cartão
    // ocupa a célula inteira; se o conteúdo natural não cabe, encolhe por igual (ajuste < 1)
    readonly property var celula: tipo?.celula ?? null
    readonly property real ajuste: celula && conteudo.item ? Math.min(1, celula[0] / Math.max(1, conteudo.item.implicitWidth), celula[1] / Math.max(1, conteudo.item.implicitHeight)) : 1
    readonly property real escalaEfetiva: escala * ajuste
    readonly property real larguraBase: conteudo.width * ajuste
    readonly property real alturaBase: conteudo.height * ajuste
    readonly property real larguraVisivel: larguraBase * escala
    readonly property real alturaVisivel: alturaBase * escala
    // área que recebe clique fora do modo de edição (o tamanho que aparece na tela)
    readonly property alias areaClique: area

    property bool arrastandoTamanho: false
    property real escalaAoVivo: 1
    // redimensionar ancora no centro: enquanto puxa, desloca metade do que cresceu
    // ponto que fica parado enquanto o tamanho muda (fração do widget): o canto oposto ao puxado
    property real pivoX: 0.5
    property real pivoY: 0.5
    readonly property real centroDx: arrastandoTamanho ? larguraBase * ((instancia.escala ?? 1) - escalaAoVivo) * pivoX : 0
    readonly property real centroDy: arrastandoTamanho ? alturaBase * ((instancia.escala ?? 1) - escalaAoVivo) * pivoY : 0
    // o serviço precisa do tamanho natural e da tela para manter o centro em Widgets.escalar
    function registrarTamanho(): void {
        if (conteudo.width <= 0 || larguraTela <= 0)
            return;
        Widgets.tamanhos = Object.assign({}, Widgets.tamanhos, {
            [idInstancia]: {
                w: larguraBase,
                h: alturaBase,
                tw: larguraTela,
                th: alturaTela
            }
        });
    }
    onLarguraTelaChanged: registrarTamanho()
    onAlturaTelaChanged: registrarTamanho()

    // nitidez quando escalado: texto nativo e camadas (layer) rasterizam no tamanho natural e o
    // scale só estica o bitmap (borrado). Escalado ≠ 1 → texto vira CurveRendering (vetorial) e
    // as camadas renderizam no tamanho final; volta ao original na escala 1
    readonly property bool escalado: Math.abs(escalaEfetiva - 1) > 0.01
    onEscaladoChanged: nitidez.agendar()
    QtObject {
        id: nitidez

        property var originais: new Map()
        property var vigiados: []

        function agendar() {
            timerNitidez.restart();
        }

        function aplicar(item) {
            if (!item)
                return;
            if (item.renderType !== undefined && (item instanceof Text || item instanceof TextInput || item instanceof TextEdit)) {
                if (root.escalado) {
                    if (!originais.has(item))
                        originais.set(item, {
                            renderType: item.renderType
                        });
                    if (item.renderType !== Text.CurveRendering)
                        item.renderType = Text.CurveRendering;
                } else if (originais.has(item)) {
                    item.renderType = originais.get(item).renderType;
                }
            }
            if (item !== conteudo && item.layer && item.layer.enabled) {
                if (root.escalado) {
                    const it = item;
                    it.layer.textureSize = Qt.binding(() => Qt.size(Math.ceil(it.width * root.escalaEfetiva * root.dpr), Math.ceil(it.height * root.escalaEfetiva * root.dpr)));
                } else {
                    item.layer.textureSize = Qt.size(0, 0);
                }
            }
            if (root.escalado && vigiados.indexOf(item) < 0) {
                vigiados.push(item);
                item.childrenChanged.connect(agendar);
            }
            const filhos = item.children;
            for (let i = 0; i < filhos.length; i++)
                aplicar(filhos[i]);
        }
    }
    readonly property real dpr: Screen.devicePixelRatio || 1
    Timer {
        id: timerNitidez

        interval: 50
        onTriggered: if (conteudo.item && (root.escalado || nitidez.originais.size > 0))
            nitidez.aplicar(conteudo.item)
    }

    // aparência escolhida no editor (opcoes.aparencia): opacidade, fundo desfocado, cor, sombra
    readonly property var aparencia: instancia.opcoes?.aparencia ?? ({})
    readonly property real opacidade: aparencia.opacidade ?? 1
    readonly property bool desfoque: aparencia.desfoque ?? false
    readonly property string cor: aparencia.cor ?? ""
    readonly property bool sombra: aparencia.sombra ?? false
    // inverte claro/escuro (luminosidade, mantém matiz) — shaders/inverterClaro.frag
    readonly property bool invertido: aparencia.invertido ?? false
    // sem o cartão de fundo: nos cael_* o próprio Cartao some; nos do ii um shader tira a cor do cartão
    readonly property bool semFundo: aparencia.fundo === "nenhum"
    readonly property bool ehCael: (tipo?.arquivo ?? "").startsWith("caelestia/")
    // travado: não arrasta nem muda de tamanho (seleciona e configura normalmente)
    readonly property bool travado: aparencia.travado ?? false
    readonly property color corEscolhida: {
        switch (cor) {
        case "primaria":
            return Colours.palette.m3primary;
        case "secundaria":
            return Colours.palette.m3secondary;
        case "terciaria":
            return Colours.palette.m3tertiary;
        case "branco":
            return "#ffffff";
        case "preto":
            return "#101010";
        }
        return "transparent";
    }

    // procura vizinhos a menos de "alcance" px: encosta (com Widgets.espacoIma de folga) ou alinha
    // bordas. Também devolve as réguas (a borda em comum, do topo ao pé dos dois)
    function imantar(px: real, py: real): var {
        const alcance = 24, folga = Widgets.espacoIma;
        const w = width, h = height;
        let melhorX = null, distX = alcance, melhorY = null, distY = alcance, reguaX = null, reguaY = null;
        for (const o of parent.children) {
            if (o === root || o.idInstancia === undefined || !o.visible || o.width <= 0)
                continue;
            // os da mesma seleção andam juntos: não servem de ímã
            if (root.naSelecao && o.naSelecao)
                continue;
            const ox = o.baseX, oy = o.baseY, ow = o.width, oh = o.height;
            const cruzaY = py < oy + oh + alcance && py + h > oy - alcance;
            const cruzaX = px < ox + ow + alcance && px + w > ox - alcance;
            // [posição, linha da régua, espaço entre os dois]
            const candX = cruzaY ? [[ox + ow + folga, ox + ow, folga], [ox - folga - w, ox, folga], [ox, ox, 0], [ox + ow - w, ox + ow, 0]] : [];
            const candY = cruzaX ? [[oy + oh + folga, oy + oh, folga], [oy - folga - h, oy, folga], [oy, oy, 0], [oy + oh - h, oy + oh, 0]] : [];
            for (const c of candX)
                if (Math.abs(c[0] - px) < distX) {
                    distX = Math.abs(c[0] - px);
                    melhorX = c[0];
                    reguaX = {
                        x1: c[1],
                        x2: c[1],
                        y1: Math.min(py, oy),
                        y2: Math.max(py + h, oy + oh),
                        folga: c[2]
                    };
                }
            for (const c of candY)
                if (Math.abs(c[0] - py) < distY) {
                    distY = Math.abs(c[0] - py);
                    melhorY = c[0];
                    reguaY = {
                        y1: c[1],
                        y2: c[1],
                        x1: Math.min(px, ox),
                        x2: Math.max(px + w, ox + ow),
                        folga: c[2]
                    };
                }
        }
        return {
            x: melhorX,
            y: melhorY,
            reguas: [reguaX, reguaY].filter(r => r)
        };
    }

    // réguas ao vivo durante o arraste (não em grupo; Shift desliga o ímã)
    function atualizarReguas(): void {
        if (!arrastando.active || arrastando.soltoComShift || Widgets.varios) {
            if (Widgets.reguas.length)
                Widgets.reguas = [];
            return;
        }
        Widgets.reguas = imantar(x, y).reguas;
    }

    function grade(v: real): real {
        return Math.round(v / 10) * 10;
    }

    // a posição guardada vale sempre, menos durante o arraste (o DragHandler move à mão).
    // Arredondada para o pixel: texto em posição fracionada (ex. 652,8 px) sai borrado
    Binding on x {
        when: !arrastando.active
        value: Math.round(root.baseX + root.offX + root.centroDx + (root.levado ? Widgets.arrasteDx : 0))
    }
    Binding on y {
        when: !arrastando.active
        value: Math.round(root.baseY + root.offY + root.centroDy + (root.levado ? Widgets.arrasteDy : 0))
    }

    // ao soltar, encaixar, desfazer ou empurrar: desliza até o lugar em vez de pular
    property bool pronto: false
    property bool deslizando: false

    function deslizar(): void {
        deslizando = true;
        fimDeslize.restart();
    }

    Timer {
        id: fimDeslize

        interval: 320
        onTriggered: root.deslizando = false
    }

    Timer {
        running: true
        interval: 600
        onTriggered: root.pronto = true
    }

    Behavior on x {
        enabled: root.deslizando && !arrastando.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }
    Behavior on y {
        enabled: root.deslizando && !arrastando.active

        NumberAnimation {
            duration: 260
            easing.type: Easing.OutCubic
        }
    }

    width: larguraVisivel
    height: alturaVisivel
    // o selecionado fica por cima (os controles dele não somem atrás de outro widget)
    z: arrastando.active || arrastandoTamanho || levado ? 10 : selecionado ? 5 : 0

    Item {
        id: area

        anchors.fill: parent
    }

    // vidro + widget numa camada só quando invertido (as bordas folgam pra sombra)
    // entrada: ao subir o shell (ou ao entrar pela galeria) o widget aparece crescendo, um depois
    // do outro pela ordem da lista
    property real entrada: 0
    readonly property int ordem: Math.max(0, Widgets.instancias.findIndex(i => i.id === idInstancia))

    SequentialAnimation {
        id: animEntrada

        PauseAnimation {
            duration: Math.min(1400, 450 + root.ordem * 80)
        }

        Anim {
            target: root
            property: "entrada"
            to: 1
            type: Anim.DefaultSpatial
        }
    }

    // garantia: se o Loader já estava pronto (ou falhou), aparece mesmo assim
    Timer {
        running: true
        interval: 1600
        onTriggered: if (root.entrada === 0 && !animEntrada.running)
            animEntrada.start()
    }

    Connections {
        target: conteudo

        function onStatusChanged(): void {
            if (conteudo.status === Loader.Ready && root.entrada === 0 && !animEntrada.running)
                animEntrada.start();
        }
    }

    Item {
        id: pintura

        readonly property real folga: 24

        opacity: Math.min(1, root.entrada * 1.6)
        scale: Sunrice.reducedMotion ? 1 : 0.86 + 0.14 * root.entrada

        x: -folga
        y: -folga
        width: root.width + folga * 2
        height: root.height + folga * 2
        layer.enabled: root.invertido
        layer.effect: ShaderEffect {
            fragmentShader: Qt.resolvedUrl("shaders/inverterClaro.frag.qsb")
        }

        // "vidro do sistema" atrás do widget: a mesma cor e transparência da dock e dos painéis,
        // com o blur do Hyprland (regra da camada eclipse-widgets em services/Colours.qml)
        // sombra desenhada à parte, atrás do widget: o conteúdo continua nativo (nítido em
        // qualquer escala); antes a sombra virava camada do widget inteiro e borrava tudo
        RectangularShadow {
            anchors.fill: parent
            anchors.margins: pintura.folga
            visible: root.sombra
            radius: (root.aparencia.raio ?? Tokens.rounding.extraLarge) * root.escala
            blur: 18
            spread: 0
            offset: Qt.vector2d(0, 4)
            color: Qt.alpha(Colours.palette.m3shadow, 0.5)
            cached: true
        }

        StyledRect {
            anchors.fill: parent
            anchors.margins: pintura.folga
            visible: root.desfoque
            radius: (root.aparencia.raio ?? Tokens.rounding.large) * root.escala
            color: GlobalConfig.appearance.pitchBlack ? "#000000" : Colours.tPalette.m3surface
            opacity: GlobalConfig.appearance.pitchBlack ? 1 : (Colours.transparency.enabled ? Colours.transparency.base : 1)
        }

        // tira o fundo dos widgets do ii (cor do cartão conhecida → shaders/tirarFundo.frag)
        Item {
            id: recorte

            anchors.fill: parent
            layer.enabled: root.semFundo && !root.ehCael
            layer.textureSize: Qt.size(Math.ceil(width * root.dpr), Math.ceil(height * root.dpr))
            layer.effect: ShaderEffect {
                property vector4d fundo: {
                    const c = IIWCS.WidgetColorScheme.cardBgColor;
                    return Qt.vector4d(c.r, c.g, c.b, c.a);
                }
                fragmentShader: Qt.resolvedUrl("shaders/tirarFundo.frag.qsb")
            }

        // o widget em si, no tamanho natural dele e escalado a partir do canto (o ponto parado vem de Widgets.escalar)
        Loader {
            id: conteudo

            x: pintura.folga
            y: pintura.folga
            onWidthChanged: root.registrarTamanho()
            onHeightChanged: root.registrarTamanho()
            width: root.celula ? root.celula[0] / root.ajuste : (item?.implicitWidth ?? 0)
            height: root.celula ? root.celula[1] / root.ajuste : (item?.implicitHeight ?? 0)
            transformOrigin: Item.TopLeft
            scale: root.escalaEfetiva
            asynchronous: true
            enabled: !root.editando && root.interativo
            opacity: root.opacidade
            // só a cor precisa da camada (a sombra é desenhada à parte, lá atrás)
            layer.enabled: root.cor !== ""
            layer.textureSize: root.escalado ? Qt.size(Math.ceil(width * root.escalaEfetiva * root.dpr), Math.ceil(height * root.escalaEfetiva * root.dpr)) : Qt.size(0, 0)
            layer.effect: MultiEffect {
                colorization: root.cor !== "" ? (root.aparencia.intensidade ?? 0.8) : 0
                colorizationColor: root.corEscolhida
            }

            Component.onCompleted: setSource(Qt.resolvedUrl(`tipos/${root.tipo.arquivo}`), {
                widgetInstance: root.instancia,
                paused: Qt.binding(() => root.pausado)
            })

            Binding {
                target: conteudo.item
                when: conteudo.status === Loader.Ready
                property: "widgetInstance"
                value: root.instancia
            }

            Binding {
                target: conteudo.item
                when: conteudo.status === Loader.Ready
                property: "isDragging"
                value: arrastando.active
            }

            onStatusChanged: {
                if (status === Loader.Error)
                    console.warn("Widgets: não carregou", root.tipo.arquivo);
                else if (status === Loader.Ready)
                    nitidez.agendar();
            }
        }
        }
    }

    // contorno e controles do modo de edição
    StyledRect {
        anchors.fill: parent
        anchors.margins: -4
        visible: root.editando
        color: arrastando.active || root.levado ? Qt.alpha(Colours.palette.m3primary, 0.12) : root.naSelecao ? Qt.alpha(Colours.palette.m3primary, 0.06) : "transparent"
        radius: Tokens.rounding.medium
        border.width: (root.naSelecao || arrastando.active ? 3 : 2) / root.escalaCartao
        border.color: arrastando.active || root.naSelecao ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurface, pairarMoldura.hovered ? 0.7 : 0.35)
    }

    // acabou de entrar pela galeria: um anel que pulsa duas vezes
    StyledRect {
        id: anelNovo

        anchors.fill: parent
        anchors.margins: -8
        visible: opacity > 0
        opacity: 0
        color: "transparent"
        radius: Tokens.rounding.large
        border.width: 3
        border.color: Colours.palette.m3primary

        // alwaysRunToEnd + onStopped: se a camada não desenhar (tela sem quadros) e "recente" limpar no
        // meio do pulso, o anel ficava parado visível para sempre
        SequentialAnimation {
            running: Widgets.recente === root.instancia.id
            loops: 2
            alwaysRunToEnd: true
            onStopped: anelNovo.opacity = 0

            NumberAnimation {
                target: anelNovo
                property: "opacity"
                to: 1
                duration: 280
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: anelNovo
                property: "opacity"
                to: 0
                duration: 520
                easing.type: Easing.InQuad
            }
        }
    }

    // encaixa no meio da tela (com guia) a menos de 16 px; fora disso, numa grade de 10 px
    readonly property real folgaGuia: 16
    readonly property bool noMeioX: arrastando.active && !Widgets.gradeAtiva && Math.abs(x + width / 2 - larguraTela / 2) < folgaGuia
    readonly property bool noMeioY: arrastando.active && !Widgets.gradeAtiva && Math.abs(y + height / 2 - alturaTela / 2) < folgaGuia

    onNoMeioXChanged: Widgets.guiaX = noMeioX ? 0.5 : -1
    onNoMeioYChanged: Widgets.guiaY = noMeioY ? 0.5 : -1

    DragHandler {
        id: arrastando

        enabled: root.editando && !root.travado
        target: root
        cursorShape: Qt.ClosedHandCursor
        // toma o arraste do laço de seleção (Camada.qml) e não deixa ninguém tomar de volta
        grabPermissions: PointerHandler.CanTakeOverFromAnything
        property bool soltoComShift: false
        onCentroidChanged: if (active)
            soltoComShift = (centroid.modifiers & Qt.ShiftModifier) !== 0
        // em grupo: os outros da seleção seguem (Widgets.arrasteDx/Dy)
        readonly property bool emGrupo: Widgets.arrasteOrigem === root.instancia.id
        function fimGrupo(x: real, y: real): void {
            const dx = (x - root.baseX - root.offX) / root.larguraTela;
            const dy = (y - root.baseY - root.offY) / root.alturaTela;
            const ids = [...Widgets.selecao];
            Widgets.arrasteOrigem = "";
            Widgets.arrasteDx = 0;
            Widgets.arrasteDy = 0;
            Widgets.moverGrupo(ids, dx, dy);
        }
        onActiveChanged: {
            if (active) {
                // arrastar um da seleção leva todos; um de fora vira a seleção sozinho
                Widgets.selecionado = root.instancia.id;
                if (Widgets.varios && Widgets.selecao.includes(root.instancia.id)) {
                    Widgets.arrasteDx = 0;
                    Widgets.arrasteDy = 0;
                    Widgets.arrasteOrigem = root.instancia.id;
                }
                return;
            }
            Widgets.reguas = [];
            const grupo = emGrupo;
            // Shift ao soltar: fica exatamente onde está (sem grade, guia nem ímã)
            if (arrastando.soltoComShift) {
                Widgets.guiaX = -1;
                Widgets.guiaY = -1;
                if (grupo)
                    fimGrupo(Math.round(root.x), Math.round(root.y));
                else
                    Widgets.mover(root.instancia.id, Math.round(root.x) / root.larguraTela, Math.round(root.y) / root.alturaTela);
                return;
            }
            let x = root.noMeioX ? root.larguraTela / 2 - root.width / 2 : root.grade(root.x);
            let y = root.noMeioY ? root.alturaTela / 2 - root.height / 2 : root.grade(root.y);
            if (Widgets.gradeAtiva) {
                const p = Widgets.encaixarGrade(root.x, root.y, root.larguraTela, root.alturaTela);
                x = p.x;
                y = p.y;
            }
            // ímã: perto de outro widget gruda nele com um espaço fixo (vence a grade)
            const ima = root.imantar(root.x, root.y);
            if (ima.x !== null)
                x = ima.x;
            if (ima.y !== null)
                y = ima.y;
            Widgets.guiaX = -1;
            Widgets.guiaY = -1;
            root.deslizar();
            if (grupo)
                fimGrupo(x, y);
            else
                Widgets.mover(root.instancia.id, x / root.larguraTela, y / root.alturaTela);
        }
    }

    onXChanged: {
        if (arrastando.active && arrastando.emGrupo)
            Widgets.arrasteDx = x - root.baseX - root.offX;
        if (arrastando.active)
            atualizarReguas();
    }
    onYChanged: {
        if (arrastando.active && arrastando.emGrupo)
            Widgets.arrasteDy = y - root.baseY - root.offY;
        if (arrastando.active)
            atualizarReguas();
    }

    // clique seleciona (Ctrl/Shift+clique soma ou tira da seleção); duplo clique traz para a frente
    TapHandler {
        id: toque

        enabled: root.editando
        onTapped: {
            if (toque.point.modifiers & (Qt.ControlModifier | Qt.ShiftModifier))
                Widgets.alternarSelecao(root.instancia.id);
            else
                Widgets.selecionar([root.instancia.id], root.instancia.id);
            Editor.secao = "widgets";
        }
        onDoubleTapped: Widgets.paraFrente(root.instancia.id)
    }

    HoverHandler {
        id: pairarMoldura

        enabled: root.editando
        cursorShape: root.travado ? Qt.PointingHandCursor : Qt.OpenHandCursor
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.top
        anchors.bottomMargin: Tokens.spacing.small / root.escalaCartao
        visible: root.editando && (root.selecionado || pairarMoldura.hovered || hoverControles.hovered || root.cantoPairado)
        transformOrigin: Item.BottomRight
        scale: 1 / root.escalaCartao
        spacing: Tokens.spacing.extraSmall

        HoverHandler {
            id: hoverControles
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.tipo?.nome ?? ""
            color: "white"
            font: Tokens.font.label.medium
            style: Text.Outline
            styleColor: Qt.alpha("black", 0.4)
            rightPadding: Tokens.padding.small
        }

        IconButton {
            icon: "content_copy"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id);
                Widgets.emLote(() => ids.forEach(i => Widgets.duplicar(i)));
            }
        }

        IconButton {
            icon: root.semFundo ? "layers_clear" : "layers"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: !root.semFundo
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = root.semFundo ? "padrao" : "nenhum";
                Widgets.emLote(() => ids.forEach(i => Widgets.definirAparencia(i, {
                                fundo: v
                            })));
            }
        }

        IconButton {
            icon: root.travado ? "lock" : "lock_open"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: root.travado
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = !root.travado;
                Widgets.emLote(() => ids.forEach(i => Widgets.definirAparencia(i, {
                                travado: v
                            })));
            }
        }

        IconButton {
            icon: "contrast"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            checked: root.invertido
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id), v = !root.invertido;
                Widgets.emLote(() => ids.forEach(i => Widgets.definirAparencia(i, {
                                invertido: v
                            })));
            }
        }

        IconButton {
            icon: "close"
            type: IconButton.Tonal
            font: Tokens.font.icon.small
            inactiveColour: Colours.palette.m3errorContainer
            inactiveOnColour: Colours.palette.m3onErrorContainer
            onClicked: {
                const ids = Widgets.alvos(root.instancia.id);
                Widgets.emLote(() => ids.forEach(i => Widgets.remover(i)));
            }
        }
    }

    // as quatro quinas redimensionam (mantém a proporção); o canto oposto fica parado
    property bool cantoPairado: false

    Repeater {
        model: [
            {
                sx: -1,
                sy: -1
            },
            {
                sx: 1,
                sy: -1
            },
            {
                sx: -1,
                sy: 1
            },
            {
                sx: 1,
                sy: 1
            }
        ]

        Item {
            id: quina

            required property var modelData
            readonly property real lado: 28 / root.escalaCartao

            x: (modelData.sx > 0 ? root.width : 0) - lado / 2
            y: (modelData.sy > 0 ? root.height : 0) - lado / 2
            width: lado
            height: lado
            z: 20
            visible: root.editando && !root.travado

            HoverHandler {
                id: pairarQuina

                cursorShape: quina.modelData.sx === quina.modelData.sy ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
                onHoveredChanged: root.cantoPairado = hovered
            }

            DragHandler {
                id: puxar

                property real inicial: 1

                target: null
                grabPermissions: PointerHandler.CanTakeOverFromAnything
                onActiveChanged: {
                    if (active) {
                        inicial = root.instancia.escala ?? 1;
                        root.pivoX = quina.modelData.sx > 0 ? 0 : 1;
                        root.pivoY = quina.modelData.sy > 0 ? 0 : 1;
                        root.escalaAoVivo = inicial;
                        root.arrastandoTamanho = true;
                    } else {
                        Widgets.escalar(root.instancia.id, Math.round(root.escalaAoVivo * 20) / 20, root.pivoX, root.pivoY);
                        root.arrastandoTamanho = false;
                    }
                }
                onTranslationChanged: {
                    if (!active || conteudo.width <= 0)
                        return;
                    const w0 = Math.max(1, root.larguraBase * inicial);
                    const h0 = Math.max(1, root.alturaBase * inicial);
                    // crescimento pela média dos dois eixos, no sentido da quina puxada
                    const f = 1 + (quina.modelData.sx * translation.x / w0 + quina.modelData.sy * translation.y / h0) / 2;
                    root.escalaAoVivo = Math.max(0.4, Math.min(3, inicial * f));
                }
            }
        }
    }
}
