pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.components.misc
import qs.services
import qs.i18n
// módulos usados só pelos widgets carregados sob demanda: importados aqui para o Quickshell
// montá-los na partida (ele só monta o que algum arquivo carregado de cara importa)
import qs.modules.widgets.ii as Pre0
import qs.modules.widgets.tipos.clock.dateIndicator as Pre1
import qs.modules.widgets.tipos.clock.minuteMarks as Pre2

// Widgets da área de trabalho: uma janela por monitor na camada de baixo (acima do wallpaper,
// abaixo das janelas). Fora do editor só os widgets recebem clique; com o editor aberto
// (modules/editor) tudo encolhe para o cartão e o cartão inteiro vira a mesa de montagem.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: janela

        required property ShellScreen modelData

        // algum widget (ou os controles dele, que ficam fora do retângulo) neste ponto da mesa?
        // (mesa.childAt devolvia a grade de pontos por cima dos widgets)
        function widgetEm(p: point): bool {
            for (const o of mesa.children) {
                if (o.idInstancia === undefined || !o.visible)
                    continue;
                const l = mesa.mapToItem(o, p.x, p.y);
                if (o.contains(l) || o.childAt(l.x, l.y))
                    return true;
            }
            return false;
        }
        readonly property bool editando: Widgets.editando && Widgets.monitorEditando === modelData.name
        // no editor com a camada Bloqueio: a prévia da tela de bloqueio e os widgets dela
        readonly property bool bloqueio: editando && Editor.camada === "bloqueio"
        readonly property var instancias: Widgets.instancias.filter(i => i.monitor === modelData.name && Widgets.porTipo[i.tipo] && Widgets.localDe(i) === (bloqueio ? "bloqueio" : "mesa"))
        // nada redesenha com o jogo rodando ou com o fundo pausado (janela em tela cheia etc.)
        readonly property bool pausado: WallpaperPauser.paused || GameMode.enabled
        // os ids viram o modelo: mover/redimensionar troca a lista inteira, mas o ScriptModel
        // compara os valores e mantém as molduras (antes tudo era recriado e piscava)
        readonly property var ids: instancias.map(i => i.id)

        // paralaxe (services/Parallax.qml): os widgets andam junto com o wallpaper, como o
        // relógio e as letras (× widgetsFactor); parado no editor
        readonly property bool paraOn: Parallax.enabled && Parallax.widgets && !editando
        readonly property var paraView: Parallax.view(modelData)
        property real paraX: paraOn ? paraView[0] : 0
        property real paraY: paraOn ? paraView[1] : 0
        readonly property real paraDx: -paraX * (Parallax.zoom - 1) * width / 2 * Parallax.widgetsFactor
        readonly property real paraDy: -paraY * (Parallax.zoom - 1) * height / 2 * Parallax.widgetsFactor

        Behavior on paraX {
            NumberAnimation {
                duration: Parallax.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on paraY {
            NumberAnimation {
                duration: Parallax.duration
                easing.type: Easing.OutCubic
            }
        }

        screen: modelData
        // sempre de pé: além dos widgets ela recebe o botão direito na área de trabalho vazia
        visible: true
        color: "transparent"
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "eclipse-widgets"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region {
            regions: janela.editando ? [cartaoInteiro] : [cartaoInteiro, ...areas.instances]
        }

        Region {
            id: cartaoInteiro

            item: cartao.area
        }

        Variants {
            id: areas

            model: [...Array(repetidor.count).keys()]

            Region {
                required property int modelData

                item: repetidor.itemAt(modelData)?.areaClique ?? null
            }
        }

        CartaoEditor {
            id: cartao

            tela: janela.modelData.name
            ocultarNoBloqueio: false

            // ---- área de trabalho: botão direito abre o menu (modules/menudesktop) ----

            TapHandler {
                enabled: !janela.editando
                acceptedButtons: Qt.RightButton
                onTapped: ev => MenuDesktop.abrir(janela.modelData.name, ev.position.x, ev.position.y)
            }

            // ---- atalhos do cartão (só no editor) ----

            // fundo: clique tira a seleção, duplo clique abre o papel de parede
            TapHandler {
                id: toqueFundo

                // a posição vem nas coordenadas do cartão; o teste é na mesa (onde ficam os widgets)
                function noFundo(pos: point): bool {
                    const p = toqueFundo.parent.mapToItem(mesa, pos.x, pos.y);
                    return !janela.widgetEm(p) && !atalhoBarra.pairado && !atalhoDock.pairado;
                }

                enabled: janela.editando
                onTapped: ev => {
                    if (noFundo(ev.position))
                        Widgets.selecionado = "";
                }
                onDoubleTapped: ev => {
                    if (noFundo(ev.position) && !janela.bloqueio)
                        Editor.secao = "papel";
                }
            }

            // fundo: segurar e arrastar marca uma área; os widgets que ela toca ficam selecionados
            // (com Shift/Ctrl soma à seleção que já havia)
            DragHandler {
                id: laco

                property bool valendo: false
                property point de
                property point ate
                property var antes: []
                property bool somar: false

                function noFundo(p: point): bool {
                    return !janela.widgetEm(p) && !atalhoBarra.pairado && !atalhoDock.pairado;
                }

                function marcar(): void {
                    const x1 = Math.min(de.x, ate.x), x2 = Math.max(de.x, ate.x);
                    const y1 = Math.min(de.y, ate.y), y2 = Math.max(de.y, ate.y);
                    const ids = [];
                    for (const o of mesa.children) {
                        if (o.idInstancia === undefined || !o.visible || o.width <= 0)
                            continue;
                        if (o.x < x2 && o.x + o.width > x1 && o.y < y2 && o.y + o.height > y1)
                            ids.push(o.idInstancia);
                    }
                    const tudo = somar ? [...antes, ...ids.filter(i => !antes.includes(i))] : ids;
                    Widgets.selecionar(tudo, Widgets.selecionado);
                }

                enabled: janela.editando
                target: null
                // nunca rouba o arraste de um widget: começa depois do dele e cede se ele pedir
                dragThreshold: 16
                grabPermissions: PointerHandler.CanTakeOverFromItems | PointerHandler.CanTakeOverFromHandlersOfDifferentType | PointerHandler.ApprovesTakeOverByAnything
                onActiveChanged: {
                    if (active) {
                        const p = parent.mapToItem(mesa, centroid.pressPosition.x, centroid.pressPosition.y);
                        valendo = noFundo(p);
                        if (!valendo)
                            return;
                        somar = (centroid.modifiers & (Qt.ShiftModifier | Qt.ControlModifier)) !== 0;
                        antes = somar ? Widgets.selecao : [];
                        de = p;
                        // já passou do limiar: a área começa no ponto atual
                        ate = parent.mapToItem(mesa, centroid.position.x, centroid.position.y);
                        marcar();
                        Editor.secao = "widgets";
                    } else {
                        valendo = false;
                    }
                }
                onCentroidChanged: {
                    if (!active || !valendo)
                        return;
                    ate = parent.mapToItem(mesa, centroid.position.x, centroid.position.y);
                    marcar();
                }
            }

            // a barra e a dock no cartão: passar o mouse marca, clicar abre a seção
            AtalhoCartao {
                id: atalhoBarra

                readonly property string pos: GlobalConfig.forScreen(janela.modelData.name).bar.position
                readonly property real zona: Editor.zonaBarra(janela.modelData.name)

                secao: "barra"
                rotulo: Tr.tr("Barra")
                visible: Widgets.editando && !janela.bloqueio
                escala: cartao.g.s
                x: pos === "right" ? parent.width - zona : 0
                y: pos === "bottom" ? parent.height - zona : 0
                width: pos === "left" || pos === "right" ? zona : parent.width
                height: pos === "left" || pos === "right" ? parent.height : zona
            }

            AtalhoCartao {
                id: atalhoDock

                secao: "dock"
                rotulo: Tr.tr("Dock")
                escala: cartao.g.s
                visible: janela.editando && DockSettings.enabled && !janela.bloqueio
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: Math.min(parent.width * 0.5, DockSettings.pinnedApps.length * 84 + 160)
                height: 110
            }

            // grade sutil no modo de edição
            Item {
                id: mesa

                anchors.fill: parent

                Repeater {
                    id: repetidor

                    model: ScriptModel {
                        values: janela.ids
                    }

                    Moldura {
                        required property string modelData

                        idInstancia: modelData
                        paraDx: janela.paraDx
                        paraDy: janela.paraDy
                        editando: janela.editando
                        pausado: janela.pausado
                        larguraTela: mesa.width
                        alturaTela: mesa.height
                        escalaCartao: cartao.g.s
                    }
                }

                // grade de pontos (como no ii): sempre no editor, mais forte com o encaixe ligado
                Canvas {
                    id: pontos

                    readonly property real celula: mesa.width / Math.max(4, Widgets.gradeColunas)
                    readonly property real raioPonto: (Widgets.gradeAtiva ? 2.2 : 1.6) / Math.max(0.2, cartao.g.s)
                    readonly property color corPonto: Qt.alpha(Colours.palette.m3onSurface, Widgets.gradeAtiva ? 0.55 : 0.22)

                    anchors.fill: parent
                    visible: janela.editando
                    z: -1
                    renderStrategy: Canvas.Cooperative

                    onCelulaChanged: requestPaint()
                    onRaioPontoChanged: requestPaint()
                    onCorPontoChanged: requestPaint()
                    onVisibleChanged: if (visible)
                        requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.fillStyle = corPonto;
                        const c = celula;
                        for (let x = c; x < width; x += c)
                            for (let y = c; y < height; y += c) {
                                ctx.beginPath();
                                ctx.arc(x, y, raioPonto, 0, Math.PI * 2);
                                ctx.fill();
                            }
                    }
                }

                // área do laço de seleção
                StyledRect {
                    visible: laco.active && laco.valendo
                    x: Math.min(laco.de.x, laco.ate.x)
                    y: Math.min(laco.de.y, laco.ate.y)
                    width: Math.abs(laco.ate.x - laco.de.x)
                    height: Math.abs(laco.ate.y - laco.de.y)
                    z: 20
                    radius: Tokens.rounding.small / Math.max(0.2, cartao.g.s)
                    color: Qt.alpha(Colours.palette.m3primary, 0.14)
                    border.width: 2 / Math.max(0.2, cartao.g.s)
                    border.color: Colours.palette.m3primary
                }

                // réguas: a borda em comum com o vizinho em que o widget vai encostar/alinhar
                Repeater {
                    model: janela.editando ? Widgets.reguas : []

                    Item {
                        id: regua

                        required property var modelData
                        readonly property bool vertical: modelData.x1 === modelData.x2
                        readonly property real esp: 2 / Math.max(0.2, cartao.g.s)
                        readonly property real ponta: 10 / Math.max(0.2, cartao.g.s)

                        x: vertical ? modelData.x1 - esp / 2 : modelData.x1
                        y: vertical ? modelData.y1 : modelData.y1 - esp / 2
                        width: vertical ? esp : modelData.x2 - modelData.x1
                        height: vertical ? modelData.y2 - modelData.y1 : esp
                        z: 21

                        Rectangle {
                            anchors.fill: parent
                            color: Colours.palette.m3tertiary
                        }

                        // pontas da régua
                        Repeater {
                            model: 2

                            Rectangle {
                                required property int index

                                color: Colours.palette.m3tertiary
                                width: regua.vertical ? regua.ponta : regua.esp
                                height: regua.vertical ? regua.esp : regua.ponta
                                x: regua.vertical ? (regua.esp - width) / 2 : (index ? regua.width - width : 0)
                                y: regua.vertical ? (index ? regua.height - height : 0) : (regua.esp - height) / 2
                            }
                        }

                        // o espaço entre os dois, quando encostam
                        StyledRect {
                            visible: regua.modelData.folga > 0
                            anchors.centerIn: parent
                            scale: 1 / Math.max(0.2, cartao.g.s)
                            implicitWidth: medida.implicitWidth + 12
                            implicitHeight: 20
                            radius: 10
                            color: Colours.palette.m3tertiary

                            StyledText {
                                id: medida

                                anchors.centerIn: parent
                                text: `${Math.round(regua.modelData.folga)} px`
                                color: Colours.palette.m3onTertiary
                                font.pointSize: 9
                            }
                        }
                    }
                }

                // guias de alinhamento (meio da tela) enquanto arrasta
                Rectangle {
                    visible: janela.editando && Widgets.guiaX >= 0
                    x: Widgets.guiaX * mesa.width - width / 2
                    width: 2 / cartao.g.s
                    height: mesa.height
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }

                Rectangle {
                    visible: janela.editando && Widgets.guiaY >= 0
                    y: Widgets.guiaY * mesa.height - height / 2
                    width: mesa.width
                    height: 2 / cartao.g.s
                    color: Colours.palette.m3primary
                    opacity: 0.8
                }
            }
        }
    }

    // área do cartão que leva a uma seção do editor (a barra, a dock)
    component AtalhoCartao: Item {
        id: atalho

        required property string secao
        property string rotulo
        property real escala: 1
        readonly property bool pairado: pairar.hovered

        visible: Widgets.editando
        z: -1

        HoverHandler {
            id: pairar

            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            onTapped: Editor.secao = atalho.secao
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 6
            visible: pairar.hovered || Editor.secao === atalho.secao
            radius: 20
            color: Qt.alpha(Colours.palette.m3primary, pairar.hovered ? 0.12 : 0.05)
            border.width: 3
            border.color: Qt.alpha(Colours.palette.m3primary, pairar.hovered ? 0.9 : 0.45)
        }

        // "Barra · clicar para editar", no tamanho normal mesmo com o cartão encolhido
        StyledRect {
            anchors.centerIn: parent
            visible: pairar.hovered
            scale: 1 / Math.max(0.2, atalho.escala)
            implicitWidth: textoAtalho.implicitWidth + 24
            implicitHeight: 32
            radius: 16
            color: Colours.palette.m3primary

            StyledText {
                id: textoAtalho

                anchors.centerIn: parent
                text: Tr.tr("%1 · clique para editar").arg(atalho.rotulo)
                color: Colours.palette.m3onPrimary
                font.pointSize: 10
            }
        }
    }
}
