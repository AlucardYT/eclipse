pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.i18n
import "pages"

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

    readonly property var headers: ({
            home: ["touch_app", Tr.tr("Editor"), Tr.tr("Click anything on the screen to change it")],
            widget: ["widgets", selection.length > 1 ? Tr.tr("%1 widgets").arg(selection.length) : selectedEntry ? Tr.tr(selectedEntry.nome) : Tr.tr("Widget"), selection.length > 1 ? Tr.tr("Changes apply to all") : Tr.tr("Widget")],
            wallpaper: ["wallpaper", Tr.tr("Wallpaper"), Tr.tr("The background and its effects")],
            bar: ["side_navigation", Tr.tr("Bar"), Tr.tr("Drag items between zones; click one for its options")],
            dock: ["dock_to_bottom", Tr.tr("Dock"), Tr.tr("Edge, behaviour and icons")],
            dashboard: ["dashboard", Tr.tr("Dashboard"), Tr.tr("Where it opens and what each page shows")],
            add: ["add", Tr.tr("Widgets"), Tr.tr("Click to place it or drag it into position")],
            elements: ["graphic_eq", Tr.tr("Elements"), Tr.tr("What lives on the wallpaper")],
            visualizer: ["graphic_eq", Tr.tr("Visualizer"), Tr.tr("Reacts to the sound that is playing")],
            lyrics: ["lyrics", Tr.tr("Lyrics"), Tr.tr("Synced lyrics for what's playing")],
            wallbeat: ["graphic_eq", Tr.tr("Wallpaper to the beat"), Tr.tr("Background pulses with the bass")],
            parallax: ["3d_rotation", Tr.tr("Parallax"), Tr.tr("Background slides between workspaces")],
            lock: ["lock", Tr.tr("Lock Screen"), Tr.tr("Tap a card to see only its options")],
            shell: ["home", Tr.tr("Main"), Tr.tr("Colors and the look of everything")]
        })
    readonly property var header: headers[Editor.page] ?? headers.home

    radius: Tokens.rounding.extraLarge
    color: Colours.palette.m3surfaceContainer
    border.width: 1
    border.color: Colours.palette.m3outlineVariant
    clip: true

    Connections {
        target: Editor

        function onPageChanged(): void {
            enterAnim.restart();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        anchors.bottomMargin: 0
        spacing: Tokens.spacing.large

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            IconButton {
                visible: Editor.page !== "home"
                icon: "arrow_back"
                type: IconButton.Tonal
                onClicked: Editor.back()
            }

            StyledRect {
                visible: Editor.page === "home"
                implicitWidth: 48
                implicitHeight: 48
                radius: Tokens.rounding.large
                color: Colours.palette.m3secondaryContainer

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.header[0]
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
                    text: root.header[1]
                    font: Tokens.font.title.large
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: root.header[2]
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                    wrapMode: Text.WordWrap
                }
            }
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
                switch (Editor.page) {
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
                case "add":
                    return addPage;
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
                    return homePage;
                }
            }
        }
    }

    Component {
        id: homePage

        HomePage {
            panel: root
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
