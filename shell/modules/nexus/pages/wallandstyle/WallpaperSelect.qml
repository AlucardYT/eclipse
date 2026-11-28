pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Components
import Eclipse.Config
import Eclipse.I18n
import Eclipse.Images
import Eclipse.Models
import qs.components
import qs.components.controls
import qs.components.filedialog
import qs.services
import qs.utils
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    title: Tr.tr("Selecionar wallpaper")
    isSubPage: true

    property string sortColor: ""
    property var colorDistances: ({})
    property var wallpaperColors: ({})

    readonly property var sortColors: ["#e53935" // Red
        , "#1e88e5" // Blue
        , "#43a047" // Green
        , "#fdd835" // Yellow
        , "#8e24aa" // Purple
        , "#fb8c00"  // Orange
    ]

    function colorDistance(c1: color, c2: color): real {
        const dr = c1.r - c2.r;
        const dg = c1.g - c2.g;
        const db = c1.b - c2.b;
        return Math.sqrt(dr * dr + dg * dg + db * db);
    }

    function toggleSortColor(color: string) {
        if (root.sortColor === color) {
            root.sortColor = "";
        } else {
            root.sortColor = color;
            root.analyzeColors();
        }
    }

    function analyzeColors() {
        const walls = Wallpapers.list;
        const baseDir = Paths.wallsdir;
        const newDistances = {};

        for (const w of walls) {
            if (w.parentDir === baseDir && w.path in root.wallpaperColors)
                newDistances[w.path] = colorDistance(root.wallpaperColors[w.path], root.sortColor);
        }

        root.colorDistances = newDistances;
    }

    onSortColorChanged: {
        if (!sortColor) {
            wallpaperColors = ({});
            colorDistances = ({});
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.small

        Timer {
            id: resortTimer

            interval: 300
            onTriggered: {
                if (root.sortColor)
                    root.analyzeColors();
            }
        }

        SectionHeader {
            first: true
            text: Tr.tr("Geral")
        }

        ButtonRow {
            Layout.bottomMargin: Tokens.spacing.medium
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "photo_library"
                text: Tr.tr("Procurar")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: browseDialog.open()

                FileDialog {
                    id: browseDialog

                    title: Tr.tr("Selecione uma imagem")
                    filterLabel: Tr.tr("Arquivos de imagem")
                    filters: Images.validImageExtensions
                    onAccepted: path => {
                        Wallpapers.setWallpaper(path);
                    }
                }
            }

            IconTextButton {
                icon: "image_search"
                text: Tr.tr("Konachan")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                type: IconTextButton.Tonal
                disabled: !Config.background.wallpaperEnabled
                // abre o Eclipse Wallpapers (app próprio) na categoria certa
                onClicked: Quickshell.execDetached(["eclipse-wallpapers", "--categoria", "konachan"])
            }

            IconTextButton {
                icon: "view_in_ar"
                text: Tr.tr("Wallpaper Engine")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                type: IconTextButton.Tonal
                disabled: !Config.background.wallpaperEnabled
                onClicked: Quickshell.execDetached(["eclipse-wallpapers", "--categoria", "oficina"])
            }

            IconTextButton {
                icon: "shuffle"
                text: Tr.tr("Aleatório")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                type: IconTextButton.Tonal
                disabled: !Config.background.wallpaperEnabled
                onClicked: {
                    Wallpapers.setRandom();
                    root.nState.closeSubPage();
                }
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.medium
            text: Tr.tr("Wallpapers em destaque")
            font: Tokens.font.title.small
        }

        GridLayout {
            property list<var> featuredList: [
                {
                    path: "assets/wallpapers/Gravitation.png",
                    name: "Gravitation",
                    author: "PixelKhaos"
                },
                {
                    path: "assets/wallpapers/CelestialTech.png",
                    name: "CelestialTech",
                    author: "DiM"
                },
                {
                    path: "assets/wallpapers/Material-Nebula.png",
                    name: "Material-Nebula",
                    author: "DiM"
                },
                {
                    path: "assets/wallpapers/Material-Wave.png",
                    name: "Material-Wave",
                    author: "Marv"
                },
                {
                    path: "assets/wallpapers/Minimal-Paper.png",
                    name: "Minimal-Paper",
                    author: "Forger"
                },
                {
                    path: "assets/wallpapers/silly-lestia.png",
                    name: "silly-lestia",
                    author: "DiM"
                }
            ]

            Layout.fillWidth: true

            columns: Config.nexus.wallpapersPerRow
            rowSpacing: Tokens.spacing.medium
            columnSpacing: Tokens.spacing.large

            Repeater {
                model: parent.featuredList

                WallItem {
                    required property var modelData

                    imgHeight: Math.round(width * 0.3)
                    radius: Tokens.rounding.extraLarge
                    source: Quickshell.shellPath(modelData.path)
                    text: modelData.name
                    fillLabel: false
                    onClicked: {
                        Wallpapers.setWallpaper(Quickshell.shellPath(modelData.path));
                    }
                }
            }
        }

        // Color sorting and type filtering
        RowLayout {
            Layout.topMargin: Tokens.spacing.medium
            Layout.fillWidth: true
            z: typeFilterBtn.expanded ? 1 : 0

            Item {
                Layout.fillWidth: true
            }

            Row {
                spacing: Tokens.spacing.small

                Repeater {
                    model: root.sortColors

                    delegate: StyledRect {
                        id: swatch

                        required property string modelData
                        readonly property bool selected: root.sortColor === modelData

                        implicitWidth: Tokens.padding.extraLargeIncreased
                        implicitHeight: Tokens.padding.extraLargeIncreased
                        radius: selected ? Tokens.rounding.medium : implicitHeight / 2
                        color: modelData

                        Behavior on radius {
                            Anim {
                                type: Anim.FastSpatial
                            }
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: "check"
                            color: Colours.on(swatch.modelData)
                            fontStyle: Tokens.font.icon.medium
                            opacity: swatch.selected ? 1 : 0
                            scale: swatch.selected ? 1 : 0.5

                            Behavior on opacity {
                                Anim {
                                    type: Anim.FastEffects
                                }
                            }

                            Behavior on scale {
                                Anim {
                                    type: Anim.FastSpatial
                                }
                            }
                        }

                        StateLayer {
                            color: Colours.on(swatch.modelData)
                            onClicked: root.toggleSortColor(swatch.modelData)
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
            }

            SplitButton {
                id: typeFilterBtn

                type: SplitButton.Tonal
                fallbackIcon: "collections"
                fallbackText: Tr.tr("Todos")
                minLeftWidth: 100

                menuItems: [
                    MenuItem {
                        property string filterValue: "all"
                        text: Tr.tr("Todos")
                        icon: "collections"
                        onClicked: {
                            if (root.nState) root.nState.wallpaperFilterType = "all"
                        }
                    },
                    MenuItem {
                        property string filterValue: "image"
                        text: Tr.tr("Imagens")
                        icon: "image"
                        onClicked: {
                            if (root.nState) root.nState.wallpaperFilterType = "image"
                        }
                    },
                    MenuItem {
                        property string filterValue: "gif"
                        text: Tr.tr("GIFs")
                        icon: "gif"
                        onClicked: {
                            if (root.nState) root.nState.wallpaperFilterType = "gif"
                        }
                    },
                    MenuItem {
                        property string filterValue: "video"
                        text: Tr.tr("Vídeos")
                        icon: "movie"
                        onClicked: {
                            if (root.nState) root.nState.wallpaperFilterType = "video"
                        }
                    }
                ]

                active: {
                    const f = root.nState ? root.nState.wallpaperFilterType : "all";
                    return menuItems.find(m => m.filterValue === f) ?? menuItems[0];
                }
            }
        }

        StyledText {
            Layout.topMargin: Tokens.spacing.large
            text: Tr.tr("Wallpapers locais")
            font: Tokens.font.title.small
        }

        GridLayout {
            Layout.fillWidth: true
            visible: localWalls.count > 0

            columns: Config.nexus.wallpapersPerRow
            rowSpacing: Tokens.spacing.medium
            columnSpacing: Tokens.spacing.large

            Repeater {
                id: localWalls

                model: {
                    const walls = Wallpapers.list;
                    const baseDir = Paths.wallsdir;
                    const categories = {};
                    const list = [];
                    const filter = root.nState ? root.nState.wallpaperFilterType : "all";

                    for (const w of walls) {
                        const isVid = Images.isVideo(w.name);
                        const isGif = w.name.toLowerCase().endsWith(".gif");
                        const isImg = Images.isValidImageByName(w.name) && !isGif;

                        let matches = false;
                        if (filter === "all") {
                            matches = true;
                        } else if (filter === "video" && isVid) {
                            matches = true;
                        } else if (filter === "gif" && isGif) {
                            matches = true;
                        } else if (filter === "image" && isImg) {
                            matches = true;
                        }

                        if (!matches)
                            continue;

                        if (w.parentDir !== baseDir) {
                            const category = Wallpapers.getCategoryFor(w);
                            if (category === "Wallpaper Engine")
                                continue;
                            if (category && (!(category in categories) || categories[category].name.localeCompare(w.name) > 0))
                                categories[category] = w;
                        } else {
                            list.push(w);
                        }
                    }

                    for (const cat in categories) {
                        list.push(categories[cat]);
                    }

                    // Sort by color distance if sortColor is set
                    if (root.sortColor) {
                        const distances = root.colorDistances;
                        list.sort((a, b) => {
                            const distA = distances[a.path] ?? Infinity;
                            const distB = distances[b.path] ?? Infinity;
                            return distA === distB ? a.name.localeCompare(b.name) : distA - distB;
                        });
                    } else {
                        list.sort((a, b) => a.name.localeCompare(b.name));
                    }

                    while (list.length < Config.nexus.wallpapersPerRow)
                        list.push(null);
                    return list;
                }

                WallItem {
                    id: wallItem

                    required property FileSystemEntry modelData

                    // Empty placeholders for sizing
                    opacity: modelData ? 1 : 0
                    enabled: modelData

                    source: modelData ? Wallpapers.getThumbnailPath(modelData.path) : ""
                    realPath: modelData ? modelData.path : ""
                    text: {
                        if (!modelData)
                            return "";

                        if (modelData.parentDir !== Paths.wallsdir) {
                            const category = Wallpapers.getCategoryFor(modelData);
                            return category.slice(0, 1).toUpperCase() + category.slice(1);
                        }
                        return modelData.name;
                    }
                    onClicked: {
                        if (modelData.parentDir !== Paths.wallsdir) {
                            root.nState.selectedWallpaperCategory = Wallpapers.getCategoryFor(modelData);
                            root.nState.openSubPage(2); // Category page
                        } else {
                            Wallpapers.setWallpaper(modelData.path);
                        }
                    }

                    ImageAnalyser {
                        rescaleSize: 64
                        source: root.sortColor && wallItem.modelData && wallItem.modelData.parentDir === Paths.wallsdir && !(wallItem.modelData.path in root.wallpaperColors) ? Wallpapers.getThumbnailPath(wallItem.modelData.path) : ""
                        onDominantColourChanged: {
                            if (!source || !root.sortColor || !wallItem.modelData)
                                return;
                            root.wallpaperColors[wallItem.modelData.path] = dominantColour;
                            resortTimer.restart();
                        }
                    }
                }
            }
        }

        Loader {
            Layout.fillWidth: true

            asynchronous: true
            active: localWalls.count === 0
            visible: active

            sourceComponent: StyledRect {
                color: Colours.tPalette.m3surfaceContainer
                radius: Tokens.rounding.extraLarge
                implicitHeight: noWallsLayout.implicitHeight + Tokens.padding.extraExtraLarge * 2

                ColumnLayout {
                    id: noWallsLayout

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "hide_image"
                        color: Colours.palette.m3outline
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Tr.tr("Nenhum wallpaper local encontrado")
                        color: Colours.palette.m3outline
                        font: Tokens.font.title.small
                    }
                }
            }
        }
    }
}
