pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus
import qs.i18n
import "secoes"

// Painel do editor (à direita do cartão): a página da seção escolhida na barra de ferramentas.
// "Mais opções" abre aqui dentro a página do Nexus correspondente (abrirNexus), com a seta de
// voltar trazendo de volta a seção.
StyledRect {
    id: root

    property string monitor
    property var cartao: ({ x: 0, y: 0, s: 1, p: 0 })
    property real larguraTela
    property real alturaTela
    // onde o "fantasma" de um widget arrastado é desenhado (a janela inteira do editor)
    property Item fantasmaPai

    property Item paginaNexus: null
    onPaginaNexusChanged: Editor.painelLargo = !!paginaNexus
    property NexusState estadoNexus: null

    readonly property var cabecalhos: ({
            estilo: [Tr.tr("Estilo"), Tr.tr("Cores, modo e presets do visual")],
            papel: [Tr.tr("Papel de parede"), Tr.tr("A imagem do fundo e o que aparece sobre ela")],
            widgets: [Tr.tr("Widgets"), Tr.tr("Clique para pôr no cartão ou arraste até o lugar")],
            barra: [Tr.tr("Barra"), Tr.tr("Posição, itens e comportamento")],
            dock: [Tr.tr("Dock"), Tr.tr("A dock flutuante e os apps dela")],
            bloqueio: [Tr.tr("Bloqueio"), Tr.tr("A tela de bloqueio: fundo, o que aparece e tamanho")]
        })

    readonly property var icones: ({
            estilo: "palette",
            papel: "wallpaper",
            widgets: "widgets",
            barra: "side_navigation",
            dock: "dock_to_bottom",
            bloqueio: "lock"
        })

    // página p do Nexus (PageCompRegistry), já na subpágina s, dentro do painel
    function abrirNexus(p: int, s: int): void {
        fecharNexus();
        const estado = estadoComp.createObject(root);
        if (s > 0)
            estado.subPageIdxStack = [s];
        const inc = PageCompRegistry.pageComps[p].incubateObject(hospedeNexus, {
            nState: estado
        });
        const pronto = () => {
            inc.object.anchors.fill = hospedeNexus;
            root.paginaNexus = inc.object;
            root.estadoNexus = estado;
        };
        if (inc.status === Component.Ready)
            pronto();
        else
            inc.onStatusChanged = st => {
                if (st === Component.Ready)
                    pronto();
            };
    }

    function fecharNexus(): void {
        paginaNexus?.destroy();
        estadoNexus?.destroy();
        paginaNexus = null;
        estadoNexus = null;
    }

    Connections {
        target: Editor

        function onSecaoChanged(): void {
            root.fecharNexus();
            entrada.restart();
        }

        function onAtivoChanged(): void {
            if (!Editor.ativo)
                root.fecharNexus();
        }
    }

    Component {
        id: estadoComp

        NexusState {
            id: estado

            onClose: Qt.callLater(root.fecharNexus)
            // voltar da primeira subpágina = voltar para a seção do editor
            onSubPageClosed: {
                if (subPageIdxStack.length <= 1)
                    Qt.callLater(root.fecharNexus);
            }
        }
    }

    radius: Tokens.rounding.extraLarge
    color: Colours.palette.m3surfaceContainer
    border.width: 1
    border.color: Colours.palette.m3outlineVariant
    clip: true

    // ---- seção ----

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        anchors.bottomMargin: 0
        spacing: Tokens.spacing.large
        visible: !root.paginaNexus

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            StyledRect {
                implicitWidth: 48
                implicitHeight: 48
                radius: Tokens.rounding.large
                color: Colours.palette.m3secondaryContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.icones[Editor.secao] ?? "palette"
                    color: Colours.palette.m3onSecondaryContainer
                    fill: 1
                    fontStyle: Tokens.font.icon.medium
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: root.cabecalhos[Editor.secao]?.[0] ?? ""
                    font: Tokens.font.title.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: root.cabecalhos[Editor.secao]?.[1] ?? ""
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    wrapMode: Text.WordWrap
                }
            }
        }

        Loader {
            id: secao

            Layout.fillWidth: true
            Layout.fillHeight: true
            asynchronous: false
            active: Editor.visivel
            transform: Translate {
                id: deslize
            }

            ParallelAnimation {
                id: entrada

                Anim {
                    target: secao
                    property: "opacity"
                    from: 0
                    to: 1
                    type: Anim.DefaultEffects
                }

                Anim {
                    target: deslize
                    property: "y"
                    from: 18
                    to: 0
                    type: Anim.DefaultSpatial
                }
            }

            sourceComponent: {
                switch (Editor.secao) {
                case "papel":
                    return compPapel;
                case "widgets":
                    return compWidgets;
                case "barra":
                    return compBarra;
                case "dock":
                    return compDock;
                case "bloqueio":
                    return compBloqueio;
                default:
                    return compEstilo;
                }
            }
        }
    }

    Component {
        id: compEstilo

        Estilo {
            painel: root
        }
    }

    Component {
        id: compPapel

        Papel {
            painel: root
        }
    }

    Component {
        id: compWidgets

        WidgetsSecao {
            painel: root
        }
    }

    Component {
        id: compBarra

        Barra {
            painel: root
        }
    }

    Component {
        id: compBloqueio

        Bloqueio {
            painel: root
        }
    }

    Component {
        id: compDock

        Dock {
            painel: root
        }
    }

    // ---- página do Nexus aberta por "mais opções" ----

    Item {
        id: hospedeNexus

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        visible: !!root.paginaNexus
    }

    // volta para a seção do editor (as páginas raiz do Nexus não têm seta de voltar)
    IconButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        z: 2
        visible: !!root.paginaNexus
        icon: "close"
        type: IconButton.Tonal
        onClicked: root.fecharNexus()
    }
}
