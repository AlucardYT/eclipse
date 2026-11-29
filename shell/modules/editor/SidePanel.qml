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
    property var card: ({ x: 0, y: 0, s: 1, p: 0 })
    property real screenWidth
    property real screenHeight
    property Item ghostParent

    property Item nexusPage: null
    onNexusPageChanged: Editor.panelWide = !!nexusPage
    property NexusState nexusState: null

    readonly property var cabecalhos: ({
            estilo: [Tr.tr("Style"), Tr.tr("Colors, mode and presets")],
            papel: [Tr.tr("Wallpaper"), Tr.tr("Background image and what sits on it")],
            widgets: [Tr.tr("Widgets"), Tr.tr("Click to add or drag into place")],
            barra: [Tr.tr("Bar"), Tr.tr("Position, items and behavior")],
            dock: [Tr.tr("Dock"), Tr.tr("Floating dock and its apps")]
        })

    readonly property var icons: ({
            estilo: "palette",
            papel: "wallpaper",
            widgets: "widgets",
            barra: "side_navigation",
            dock: "dock_to_bottom"
        })

    function openNexus(p: int, s: int): void {
        closeNexus();
        const estado = stateComp.createObject(root);
        if (s > 0)
            estado.subPageIdxStack = [s];
        const inc = PageCompRegistry.pageComps[p].incubateObject(nexusHost, {
            nState: estado
        });
        const pronto = () => {
            inc.object.anchors.fill = nexusHost;
            root.nexusPage = inc.object;
            root.nexusState = estado;
        };
        if (inc.status === Component.Ready)
            pronto();
        else
            inc.onStatusChanged = st => {
                if (st === Component.Ready)
                    pronto();
            };
    }

    function closeNexus(): void {
        nexusPage?.destroy();
        nexusState?.destroy();
        nexusPage = null;
        nexusState = null;
    }

    Connections {
        target: Editor

        function onSecaoChanged(): void {
            root.closeNexus();
            entrada.restart();
        }

        function onAtivoChanged(): void {
            if (!Editor.ativo)
                root.closeNexus();
        }
    }

    Component {
        id: stateComp

        NexusState {
            id: estado

            onClose: Qt.callLater(root.closeNexus)
            onSubPageClosed: {
                if (subPageIdxStack.length <= 1)
                    Qt.callLater(root.closeNexus);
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
        visible: !root.nexusPage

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
                    text: root.icons[Editor.secao] ?? "palette"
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
            active: Editor.shown
            transform: Translate {
                id: slideAnim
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
                    target: slideAnim
                    property: "y"
                    from: 18
                    to: 0
                    type: Anim.DefaultSpatial
                }
            }

            sourceComponent: {
                switch (Editor.secao) {
                case "papel":
                    return compWallpaper;
                case "widgets":
                    return compWidgets;
                case "barra":
                    return compBar;
                case "dock":
                    return compDock;
                default:
                    return compStyle;
                }
            }
        }
    }

    Component {
        id: compStyle

        StyleSection {
            painel: root
        }
    }

    Component {
        id: compWallpaper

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
        id: compBar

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
        id: nexusHost

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        visible: !!root.nexusPage
    }

    IconButton {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Tokens.padding.large
        z: 2
        visible: !!root.nexusPage
        icon: "close"
        type: IconButton.Tonal
        onClicked: root.closeNexus()
    }
}
