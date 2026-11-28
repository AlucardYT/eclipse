pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

// Editor do Eclipse (services/Editor.qml), no jeito da visão geral do GNOME: o wallpaper
// desfocado na tela toda, a área de trabalho (com barra e dock) num cartão no meio, a barra
// de ferramentas em cima e o painel à direita. Esta janela tem só a barra de ferramentas,
// o painel e as dicas; o cartão é desenhado pelas próprias janelas do shell, encolhidas.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: janela

        required property ShellScreen modelData
        readonly property bool minha: Editor.monitor === modelData.name
        readonly property var g: Editor.geometria(modelData.name, width, height)
        readonly property real larguraCartao: width * g.s
        readonly property real alturaCartao: height * g.s
        // entrada escalonada: o cartão encolhe primeiro, depois a barra, o painel e as dicas
        // (na saída é o contrário: o painel some antes de o cartão voltar)
        readonly property real pBarra: Math.max(0, Math.min(1, (Editor.progresso - 0.15) / 0.85))
        readonly property real pPainel: Math.max(0, Math.min(1, (Editor.progresso - 0.25) / 0.75))
        readonly property real pDicas: Math.max(0, Math.min(1, (Editor.progresso - 0.45) / 0.55))

        screen: modelData
        visible: minha && Editor.visivel
        color: "transparent"
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "eclipse-editor"
        WlrLayershell.keyboardFocus: Editor.ativo && minha ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        mask: Region {
            regions: [regFerramentas, regPainel, regDicas]
        }

        Region {
            id: regFerramentas

            item: ferramentas
        }

        Region {
            id: regPainel

            item: Editor.painelAberto ? painel : null
        }

        Region {
            id: regDicas

            item: dicas
        }

        Item {
            id: raiz

            anchors.fill: parent
            focus: true

            // ---- teclado ----
            Keys.onPressed: ev => {
                const ctrl = ev.modifiers & Qt.ControlModifier;
                const shift = ev.modifiers & Qt.ShiftModifier;
                const sel = Widgets.selecionado;
                const ids = Widgets.selecao.length ? Widgets.selecao : (sel ? [sel] : []);
                // setas seguidas viram um passo só no desfazer (como no empurrar de um)
                const empurrarTodos = (dx, dy) => {
                    if (ids.length === 1)
                        return Widgets.empurrar(sel, dx, dy, shift);
                    Widgets._guardar("empurrar:" + ids.join(","));
                    Widgets._lote = true;
                    ids.forEach(i => Widgets.empurrar(i, dx, dy, shift));
                    Widgets._lote = false;
                };
                const passo = 0.0025; // com Shift: 1 px (Widgets.empurrar)
                if (ev.key === Qt.Key_Escape) {
                    if (painel.paginaNexus)
                        painel.fecharNexus();
                    else if (sel)
                        Widgets.selecionado = "";
                    else
                        Editor.fechar();
                } else if (ctrl && ev.key === Qt.Key_Z) {
                    if (shift)
                        Widgets.refazer();
                    else
                        Widgets.desfazer();
                } else if (ctrl && ev.key === Qt.Key_Y) {
                    Widgets.refazer();
                } else if (ctrl && ev.key === Qt.Key_A) {
                    // todos desta tela
                    const daTela = Widgets.doMonitor(janela.modelData.name).map(i => i.id);
                    Widgets.selecionar(daTela, sel);
                } else if (ctrl && ev.key === Qt.Key_D && sel) {
                    Widgets.emLote(() => ids.forEach(i => Widgets.duplicar(i)));
                } else if ((ev.key === Qt.Key_Delete || ev.key === Qt.Key_Backspace) && sel) {
                    Widgets.emLote(() => ids.forEach(i => Widgets.remover(i)));
                } else if (ev.key === Qt.Key_Left && sel) {
                    empurrarTodos(-passo, 0);
                } else if (ev.key === Qt.Key_Right && sel) {
                    empurrarTodos(passo, 0);
                } else if (ev.key === Qt.Key_Up && sel) {
                    empurrarTodos(0, -passo * 16 / 9);
                } else if (ev.key === Qt.Key_Down && sel) {
                    empurrarTodos(0, passo * 16 / 9);
                } else if (ev.key === Qt.Key_G && !ctrl) {
                    Widgets.definirGrade({
                        ativa: !Widgets.gradeAtiva
                    });
                } else if (ev.key === Qt.Key_Tab) {
                    Editor.painelAberto = !Editor.painelAberto;
                } else if (ev.key >= Qt.Key_1 && ev.key <= Qt.Key_6 && (ev.modifiers & Qt.AltModifier)) {
                    Editor.secao = Editor.secoes[ev.key - Qt.Key_1];
                    Editor.painelAberto = true;
                } else {
                    return;
                }
                ev.accepted = true;
            }

            Ferramentas {
                id: ferramentas

                // centrada no espaço à esquerda do painel (não passa por baixo dele); só ícones se não couber
                readonly property real livre: janela.width - (Editor.larguraPainel + Editor.margem * 2) * Editor.abertura
                compacto: livre < 1180
                x: Math.max(Tokens.padding.large, (livre - width) / 2)

                y: Math.max(Tokens.padding.large, janela.g.y - height - Tokens.padding.extraLarge) - (1 - janela.pBarra) * 72
                opacity: janela.pBarra
                scale: 0.92 + 0.08 * janela.pBarra
            }

            // dicas embaixo do cartão
            RowLayout {
                id: dicas

                x: janela.g.x + (janela.larguraCartao - width) / 2
                y: janela.g.y + janela.alturaCartao + Tokens.padding.large + (1 - janela.pDicas) * 24
                opacity: janela.pDicas
                scale: Math.min(1, janela.larguraCartao / Math.max(1, implicitWidth))
                spacing: Tokens.spacing.small

                Dica {
                    tecla: "Esc"
                    texto: Tr.tr("sair")
                }

                Dica {
                    tecla: "Tab"
                    texto: Editor.painelAberto ? Tr.tr("esconder painel") : Tr.tr("mostrar painel")
                }

                Dica {
                    tecla: "Ctrl+Z"
                    texto: Tr.tr("desfazer")
                }

                Dica {
                    tecla: "G"
                    texto: Widgets.gradeAtiva ? Tr.tr("tirar a grade") : Tr.tr("grade")
                }

                Dica {
                    visible: !!Widgets.selecionado
                    tecla: "Del"
                    texto: Tr.tr("tirar widget")
                }

                Dica {
                    visible: !!Widgets.selecionado
                    tecla: "← ↑ → ↓"
                    texto: Tr.tr("ajustar")
                }

                Dica {
                    visible: !Widgets.selecionado
                    tecla: Tr.tr("arrastar")
                    texto: Tr.tr("seleciona vários")
                }

                Dica {
                    visible: !Widgets.selecionado
                    tecla: Tr.tr("2 cliques")
                    texto: Tr.tr("troca o wallpaper")
                }
            }

            PainelLateral {
                id: painel

                monitor: janela.modelData.name
                cartao: janela.g
                larguraTela: janela.width
                alturaTela: janela.height
                fantasmaPai: raiz

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: Editor.margem
                anchors.bottomMargin: Editor.margem
                width: Editor.larguraPainel
                x: janela.width - (width + Editor.margem) * (0.35 + 0.65 * janela.pPainel) * Editor.abertura
                opacity: janela.pPainel * Editor.abertura
                scale: 0.96 + 0.04 * janela.pPainel
                transformOrigin: Item.Right
                visible: opacity > 0
            }
        }
    }

    component Dica: StyledRect {
        id: dica

        property string tecla
        property string texto

        implicitHeight: 32
        implicitWidth: linha.implicitWidth + Tokens.padding.medium * 2
        radius: Tokens.rounding.full
        color: Qt.alpha(Colours.palette.m3surfaceContainer, 0.85)

        RowLayout {
            id: linha

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            StyledRect {
                implicitHeight: 22
                implicitWidth: teclaTexto.implicitWidth + 12
                radius: 6
                color: Colours.palette.m3surfaceContainerHighest

                StyledText {
                    id: teclaTexto

                    anchors.centerIn: parent
                    text: dica.tecla
                    color: Colours.palette.m3onSurface
                    font: Tokens.font.label.small
                }
            }

            StyledText {
                text: dica.texto
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }
        }
    }
}
