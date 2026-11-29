pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus
import qs.i18n
import "sections"

StyledRect {
    id: root

    property string monitor
    property var cartao: ({ x: 0, y: 0, s: 1, p: 0 })
    property real larguraTela
    property real alturaTela
    property Item fantasmaPai

    property Item paginaNexus: null
    onPaginaNexusChanged: Editor.painelLargo = !!paginaNexus
    property NexusState estadoNexus: null

    readonly property var cabecalhos: ({
            estilo: [Tr.tr("Style"), Tr.tr("Colors, mode and presets")],
            papel: [Tr.tr("Wallpaper"), Tr.tr("Background image and what sits on it")],
            widgets: [Tr.tr("Widgets"), Tr.tr("Click to add or drag into place")],
            barra: [Tr.tr("Bar"), Tr.tr("Position, items and behavior")],
            dock: [Tr.tr("Dock"), Tr.tr("Floating dock and its apps")]
        })

    readonly property var icones: ({
            estilo: "palette",
            papel: "wallpaper",
            widgets: "widgets",
            barra: "side_navigation",
            dock: "dock_to_bottom"
        })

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
                default:
                    return compEstilo;
                }
            }
        }
    }

    Component {
        id: compEstilo

        StyleSection {
            painel: root
        }
    }

    Component {
        id: compPapel

        WallpaperSection {
            painel: root
        }
    }

    Component {
        id: compWidgets

        WidgetsSection {
            painel: root
        }
    }

    Component {
        id: compBarra

        BarSection {
            painel: root
        }
    }


    Component {
        id: compDock

        DockSection {
            painel: root
        }
    }

    Item {
        id: hospedeNexus

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        visible: !!root.paginaNexus
    }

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
