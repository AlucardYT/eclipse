pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import "pages"
import "parts"

StyledRect {
    id: root

    property string monitor
    property var card: ({
            x: 0,
            y: 0,
            s: 1,
            p: 0
        })
    property real screenWidth
    property real screenHeight
    property Item ghostParent

    readonly property var selection: Widgets.alvos(Widgets.selectedId)
    readonly property var selectedEntry: {
        const inst = Widgets.instancias.find(i => i.id === Widgets.selectedId);
        return inst ? Widgets.byType[inst.tipo] : null;
    }

    // The page on show. It holds on to the last page while the panel slides away
    // after going back to the start, so the panel never empties on its way out.
    property string shown: Editor.page === "home" ? "add" : Editor.page
    readonly property var info: Editor.pageInfo[shown] ?? {}
    readonly property string title: shown === "widget" ? (selection.length > 1 ? Tr.tr("%1 widgets").arg(selection.length) : selectedEntry ? Tr.tr(selectedEntry.nome) : Tr.tr("Widget")) : info.label ?? ""
    readonly property string blurb: shown === "widget" ? (selection.length > 1 ? Tr.tr("Changes apply to all") : selectedEntry?.descricao ? Tr.tr(selectedEntry.descricao) : "") : info.text ?? ""
    // Sub-pages name the page they belong to above their title.
    readonly property string eyebrow: shown === "widget" ? Tr.tr("Widgets") : Editor.pageInfo[Editor.parents[shown]]?.label ?? info.group ?? ""

    radius: Tokens.rounding.extraLarge
    color: Colours.tPalette.m3surface
    border.width: 1
    border.color: Colours.palette.m3outlineVariant
    clip: true

    Connections {
        target: Editor

        function onPageChanged(): void {
            if (Editor.page === "home")
                return;
            root.shown = Editor.page;
            enterAnim.restart();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        anchors.bottomMargin: 0
        spacing: Tokens.spacing.large

        Hero {
            page: root.shown
            icon: root.shown === "widget" ? root.selectedEntry?.icone ?? "widgets" : root.info.icon ?? ""
            eyebrow: root.eyebrow
            title: root.title
            text: root.blurb
        }

        Loader {
            id: pageLoader

            Layout.fillWidth: true
            Layout.fillHeight: true
            active: Editor.shown
            transform: Translate {
                id: slide
            }

            ParallelAnimation {
                id: enterAnim

                Anim {
                    target: pageLoader
                    property: "opacity"
                    from: 0
                    to: 1
                    type: Anim.DefaultEffects
                }

                Anim {
                    target: slide
                    property: "y"
                    from: 18
                    to: 0
                    type: Anim.DefaultSpatial
                }
            }

            sourceComponent: {
                switch (root.shown) {
                case "widget":
                    return widgetPage;
                case "wallpaper":
                    return wallpaperPage;
                case "bar":
                    return barPage;
                case "dock":
                    return dockPage;
                case "dashboard":
                    return dashboardPage;
                case "elements":
                    return elementsPage;
                case "visualizer":
                    return visualizerPage;
                case "lyrics":
                    return lyricsPage;
                case "wallbeat":
                    return beatPage;
                case "parallax":
                    return parallaxPage;
                case "lock":
                    return lockPage;
                case "shell":
                    return shellPage;
                default:
                    return addPage;
                }
            }
        }
    }

    Component {
        id: widgetPage

        WidgetPage {}
    }

    Component {
        id: wallpaperPage

        WallpaperPage {}
    }

    Component {
        id: barPage

        BarPage {}
    }

    Component {
        id: dockPage

        DockPage {}
    }

    Component {
        id: dashboardPage

        DashboardPage {}
    }

    Component {
        id: addPage

        AddPage {
            panel: root
        }
    }

    Component {
        id: elementsPage

        ElementsPage {}
    }

    Component {
        id: visualizerPage

        VisualizerPage {}
    }

    Component {
        id: lyricsPage

        LyricsPage {}
    }

    Component {
        id: beatPage

        BeatPage {}
    }

    Component {
        id: parallaxPage

        ParallaxPage {}
    }

    Component {
        id: lockPage

        LockPage {}
    }

    Component {
        id: shellPage

        ShellPage {}
    }
}
